import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/cgm.dart';
import '../../data/repositories/cgm_repository.dart';
import 'dashboard_view_model.dart';

/// 지금 고른 펫의 연속 혈당 (최신순, 최근 약 30일). 연결이 없으면 빈 목록.
final cgmReadingsProvider = StreamProvider<List<CgmReading>>((ref) {
  final petId = ref.watch(currentPetProvider.select((p) => p?.id));
  if (petId == null) return Stream.value(const []);
  return ref.watch(cgmRepositoryProvider).watchReadings(petId);
});

/// 지금 고른 펫의 LibreLinkUp 연결.
final cgmConnectionProvider = StreamProvider<CgmConnection?>((ref) {
  final petId = ref.watch(currentPetProvider.select((p) => p?.id));
  if (petId == null) return Stream.value(null);
  return ref.watch(cgmRepositoryProvider).watchConnection(petId);
});
