import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/record.dart';
import '../app_error.dart';

final recordRepositoryProvider = Provider<RecordRepository>((ref) {
  return RecordRepository(Supabase.instance.client);
});

/// 실시간 구독으로 받아 오는 펫별 최근 기록 수. 추이 화면의 최대 기간(30일)을 넉넉히 덮는다.
const int kRecentRecordLimit = 500;

/// 서버 트리거 guard_duplicate_dose가 같은 회차의 두 번째 투여를 거부했을 때.
class DuplicateDoseException implements Exception {
  /// 투여한 가족의 표시 이름. 이름이 없으면 null (화면에서 '가족'으로 보여 준다)
  final String? writerName;
  final DateTime recordedAt;
  final double? insulinDose;

  const DuplicateDoseException({
    required this.writerName,
    required this.recordedAt,
    this.insulinDose,
  });

  static DuplicateDoseException? tryParse(PostgrestException e) {
    if (e.message != 'DUPLICATE_DOSE') return null;
    try {
      final detail = jsonDecode(e.details as String) as Map<String, dynamic>;
      return DuplicateDoseException(
        writerName: detail['writer'] as String?,
        recordedAt: DateTime.parse(detail['recorded_at'] as String).toLocal(),
        insulinDose: (detail['insulin_dose'] as num?)?.toDouble(),
      );
    } catch (_) {
      return DuplicateDoseException(
        writerName: null,
        recordedAt: DateTime.now(),
      );
    }
  }
}

class RecordRepository {
  final SupabaseClient _client;

  RecordRepository(this._client);

  /// 펫의 최근 기록을 최신순으로 실시간 구독한다.
  Stream<List<Record>> watchRecords(String petId) {
    return _client
        .from('records')
        .stream(primaryKey: ['id'])
        .eq('pet_id', petId)
        .order('recorded_at', ascending: false)
        .limit(kRecentRecordLimit)
        .map((events) => events.map((json) => Record.fromJson(json)).toList());
  }

  Future<Record> createRecord(Record record) async {
    final created = await createRecords([record]);
    return created.single;
  }

  /// 한 번의 INSERT로 저장한다. 한 건이라도 거부되면 전부 저장되지 않는다.
  Future<List<Record>> createRecords(List<Record> records) async {
    final rows = records.map((r) => r.toJson()..remove('id')).toList();
    try {
      final response = await _client.from('records').insert(rows).select();
      return response.map((json) => Record.fromJson(json)).toList();
    } on PostgrestException catch (e) {
      throw DuplicateDoseException.tryParse(e) ?? e;
    }
  }

  /// 기록의 일부 칼럼만 고친다. [changes]에 null을 넣으면 그 칼럼을 비운다.
  /// 작성자·펫·생성 시각은 바꾸지 않는다.
  Future<Record> updateRecord(String id, Map<String, Object?> changes) async {
    final data = Map<String, Object?>.of(changes)
      ..remove('id')
      ..remove('pet_id')
      ..remove('writer_id')
      ..remove('created_at');
    try {
      final response = await _client
          .from('records')
          .update(data)
          .eq('id', id)
          .select()
          .maybeSingle();
      // 다른 가족이 먼저 지웠거나 볼 수 없는 기록
      if (response == null) {
        throw const AppException(AppErrorCode.recordNotFound);
      }
      return Record.fromJson(response);
    } on PostgrestException catch (e) {
      throw DuplicateDoseException.tryParse(e) ?? e;
    }
  }

  Future<void> deleteRecord(String id) async {
    final response = await _client
        .from('records')
        .delete()
        .eq('id', id)
        .select();
    if (response.isEmpty) {
      throw const AppException(AppErrorCode.recordNotFound);
    }
  }

  /// 같은 가족 구성원의 표시 이름 (user_id → 이름).
  Future<Map<String, String>> fetchFamilyMembers(String familyId) async {
    final rows =
        await _client.rpc('family_members', params: {'p_family_id': familyId})
            as List;
    return {
      for (final r in rows)
        if (r['display_name'] != null)
          r['user_id'] as String: r['display_name'] as String,
    };
  }
}
