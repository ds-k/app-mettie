import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_error.dart';
import '../models/cgm.dart';

final cgmRepositoryProvider = Provider<CgmRepository>((ref) {
  return CgmRepository(Supabase.instance.client);
});

/// 펫별 연속 혈당 구독 수 (15분 간격 30일 ≈ 2,880개)
const int kCgmReadingLimit = 3000;

/// 서버 함수 libre-link의 오류 코드.
/// invalid_credentials | accept_terms | verify_email | no_shared_patients | rate_limited |
/// not_connected | unavailable | network
class CgmException implements Exception {
  final String code;
  const CgmException(this.code);

  @override
  String toString() => 'CgmException($code)';
}

/// 연결 결과: 바로 연결됐거나, 공유한 사람이 여럿이라 골라야 한다.
sealed class CgmConnectResult {}

class CgmConnected extends CgmConnectResult {
  final int imported;
  final String? patientName;
  CgmConnected(this.imported, this.patientName);
}

class CgmChoosePatient extends CgmConnectResult {
  final List<({String id, String name})> patients;
  CgmChoosePatient(this.patients);
}

class CgmRepository {
  final SupabaseClient _client;

  CgmRepository(this._client);

  /// 펫의 연속 혈당을 최신순으로 실시간 구독한다.
  Stream<List<CgmReading>> watchReadings(String petId) {
    return _client
        .from('cgm_readings')
        .stream(primaryKey: ['id'])
        .eq('pet_id', petId)
        .order('recorded_at', ascending: false)
        .limit(kCgmReadingLimit)
        .map((rows) => rows.map(CgmReading.fromJson).toList());
  }

  /// 펫의 LibreLinkUp 연결 (없으면 null).
  Stream<CgmConnection?> watchConnection(String petId) {
    return _client
        .from('cgm_connections')
        .stream(primaryKey: ['id'])
        .eq('pet_id', petId)
        .map(
          (rows) => rows.isEmpty ? null : CgmConnection.fromJson(rows.first),
        );
  }

  Future<Map<String, dynamic>> _invoke(Map<String, dynamic> body) async {
    try {
      final token = _client.auth.currentSession?.accessToken;
      final res = await _client.functions.invoke(
        'libre-link',
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
        body: body,
      );
      final data = res.data;
      return data is Map<String, dynamic> ? data : const {};
    } on FunctionException catch (e) {
      final details = e.details is Map ? e.details as Map : const {};
      throw CgmException(
        details['error'] as String? ??
            (e.status >= 500 ? 'unavailable' : 'network'),
      );
    } on CgmException {
      rethrow;
    } catch (_) {
      throw const CgmException('network');
    }
  }

  /// LibreLinkUp 계정으로 연결한다. 비밀번호는 서버가 로그인에만 쓰고 저장하지 않는다.
  Future<CgmConnectResult> connect({
    required String petId,
    required String email,
    required String password,
    String? patientId,
  }) async {
    final data = await _invoke({
      'action': 'connect',
      'pet_id': petId,
      'email': email,
      'password': password,
      'patient_id': ?patientId,
    });
    final choose = data['choose'];
    if (choose is List) {
      return CgmChoosePatient([
        for (final p in choose)
          (id: p['patient_id'] as String, name: (p['name'] as String?) ?? ''),
      ]);
    }
    return CgmConnected(
      (data['imported'] as num?)?.toInt() ?? 0,
      data['patient_name'] as String?,
    );
  }

  /// 지금 받기. 1분 안에 다시 누르면 서버가 건너뛴다.
  Future<int> syncNow(String petId) async {
    final data = await _invoke({'action': 'sync', 'pet_id': petId});
    return (data['imported'] as num?)?.toInt() ?? 0;
  }

  Future<void> disconnect(String petId) async {
    await _invoke({'action': 'disconnect', 'pet_id': petId});
  }

  /// LibreView 파일에서 읽은 값을 넣는다. 같은 분에 이미 값이 있으면 건너뛴다.
  /// 새로 넣은 개수를 돌려준다.
  Future<int> importReadings(String petId, List<CgmReading> readings) async {
    var inserted = 0;
    try {
      for (var i = 0; i < readings.length; i += 500) {
        final chunk = readings.skip(i).take(500);
        final rows = await _client
            .from('cgm_readings')
            .upsert(
              [for (final r in chunk) r.toInsertJson(petId)],
              onConflict: 'pet_id,recorded_at',
              ignoreDuplicates: true,
            )
            .select('id');
        inserted += rows.length;
      }
      return inserted;
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }
}
