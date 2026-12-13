import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/care_schedule.dart';
import '../../data/repositories/care_repository.dart';
import 'dashboard_view_model.dart';

// 선택된 펫의 건강 일정과 완료 이력. 펫 ID만 구독해서 펫 목록을 다시 불러와도 연결을 유지한다.

final careSchedulesProvider = StreamProvider<List<CareSchedule>>((ref) {
  final petId = ref.watch(currentPetProvider.select((p) => p?.id));
  if (petId == null) return const Stream.empty();
  return ref.watch(careRepositoryProvider).watchSchedules(petId);
});

final careLogsProvider = StreamProvider<List<CareLog>>((ref) {
  final petId = ref.watch(currentPetProvider.select((p) => p?.id));
  if (petId == null) return const Stream.empty();
  return ref.watch(careRepositoryProvider).watchLogs(petId);
});
