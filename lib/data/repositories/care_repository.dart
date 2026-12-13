import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_error.dart';
import '../models/care_schedule.dart';

final careRepositoryProvider = Provider<CareRepository>((ref) {
  return CareRepository(Supabase.instance.client);
});

class CareRepository {
  final SupabaseClient _client;

  CareRepository(this._client);

  /// 펫의 진행 중인 일정을 예정일 순으로 실시간 구독한다.
  Stream<List<CareSchedule>> watchSchedules(String petId) {
    return _client
        .from('care_schedules')
        .stream(primaryKey: ['id'])
        .eq('pet_id', petId)
        .order('next_due_on', ascending: true)
        .map(
          (rows) =>
              rows.map(CareSchedule.fromJson).where((s) => s.active).toList(),
        );
  }

  /// 내가 볼 수 있는 모든 펫(RLS)의 진행 중 일정과 펫 이름. 기기 알림 예약에 쓴다.
  Future<List<(CareSchedule, String)>> fetchActiveWithPetNames() async {
    final rows = await _client
        .from('care_schedules')
        .select('*, pets(name)')
        .eq('active', true);
    return [
      for (final r in rows)
        (
          CareSchedule.fromJson(r),
          (r['pets'] as Map?)?['name'] as String? ?? '',
        ),
    ];
  }

  /// 완료 이력 최근 100건 (최신순).
  Stream<List<CareLog>> watchLogs(String petId) {
    return _client
        .from('care_logs')
        .stream(primaryKey: ['id'])
        .eq('pet_id', petId)
        .order('done_on', ascending: false)
        .limit(100)
        .map((rows) => rows.map(CareLog.fromJson).toList());
  }

  Future<void> createSchedule(CareSchedule s) async {
    try {
      await _client.from('care_schedules').insert(s.toJson()..remove('id'));
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  Future<void> updateSchedule(CareSchedule s) async {
    try {
      await _client
          .from('care_schedules')
          .update(
            s.toJson()
              ..remove('id')
              ..remove('pet_id')
              ..['updated_at'] = DateTime.now().toUtc().toIso8601String(),
          )
          .eq('id', s.id);
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  Future<void> deleteSchedule(String id) async {
    try {
      await _client.from('care_schedules').delete().eq('id', id);
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  /// 일정 없이 한 일만 남긴다 (예: 예정에 없던 병원 진료).
  Future<void> addLog({
    required String petId,
    required CareKind kind,
    required String title,
    required DateTime doneOn,
    String? notes,
  }) async {
    try {
      await _client.from('care_logs').insert({
        'pet_id': petId,
        'kind': kind.name,
        'title': title,
        'done_on': dateOnly(doneOn),
        'notes': notes,
      });
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  /// 완료 처리: 이력을 남기고 다음 예정일로 옮긴다 (RPC complete_care).
  Future<void> complete(
    String scheduleId,
    DateTime doneOn, {
    String? notes,
  }) async {
    try {
      await _client.rpc(
        'complete_care',
        params: {
          'p_schedule_id': scheduleId,
          'p_done_on': dateOnly(doneOn),
          'p_notes': notes,
        },
      );
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }
}
