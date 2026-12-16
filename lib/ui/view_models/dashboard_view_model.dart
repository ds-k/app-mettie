import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/record.dart';
import '../../data/models/pet.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/record_repository.dart';
import '../../l10n/labels.dart';
import 'pet_management_view_model.dart'; // petsProvider 가져오기

// 홈·추이·AI 코치·건강수첩이 공유하는 "선택된 펫"과 그 기록 provider.

final selectedPetIdProvider = NotifierProvider<SelectedPetIdNotifier, String?>(
  () {
    return SelectedPetIdNotifier();
  },
);

class SelectedPetIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void selectPet(String? id) {
    state = id;
  }
}

final currentPetProvider = Provider<Pet?>((ref) {
  final petsAsync = ref.watch(petsProvider);
  final selectedPetId = ref.watch(selectedPetIdProvider);

  return petsAsync.maybeWhen(
    data: (pets) {
      if (pets.isEmpty) return null;
      if (selectedPetId != null) {
        try {
          return pets.firstWhere((p) => p.id == selectedPetId);
        } catch (_) {
          return pets.first;
        }
      }
      return pets.first;
    },
    orElse: () => null,
  );
});

/// 펫별 최근 기록 실시간 스트림 (최신순). 다두 가정에서 다른 펫의 투여 일정도 이걸로 본다.
final petRecordsProvider = StreamProvider.family<List<Record>, String>((
  ref,
  petId,
) {
  return ref.watch(recordRepositoryProvider).watchRecords(petId);
});

/// 선택된 펫의 기록. 펫 목록을 다시 불러와도 ID가 같으면 구독을 유지한다.
final recordsStreamProvider = StreamProvider<List<Record>>((ref) {
  final petId = ref.watch(currentPetProvider.select((p) => p?.id));
  if (petId == null) return const Stream.empty();

  final repo = ref.watch(recordRepositoryProvider);
  return repo.watchRecords(petId);
});

/// 가족 구성원 표시 이름 (user_id → 이름).
final familyMembersProvider =
    FutureProvider.family<Map<String, String>, String>((ref, familyId) {
      return ref.watch(recordRepositoryProvider).fetchFamilyMembers(familyId);
    });

/// 기록 작성자. 화면에서 `label`/`subject`로 언어에 맞게 보여 준다.
final writerNameProvider = Provider.family<WriterName, String>((ref, writerId) {
  final myId = ref.watch(currentUserProvider.select((u) => u?.id));
  if (writerId == myId) return const WriterName(isMe: true);
  final familyId = ref.watch(currentPetProvider.select((p) => p?.familyId));
  if (familyId == null) return const WriterName(isMe: false);
  return WriterName(
    isMe: false,
    name: ref.watch(familyMembersProvider(familyId)).value?[writerId],
  );
});

/// 1분마다 갱신되는 현재 시각. 다음 투여까지 남은 시간 같은 표시에 쓴다.
final clockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});

/// 정시마다 한 번 바뀌는 현재 시각(분·초는 0).
/// 화면 전체가 매분 다시 그려지지 않도록, 분 단위가 필요 없는 화면은 이것을 구독하고
/// 계산에는 `DateTime.now()`를 쓴다. 남은 시간처럼 분 단위 표시는 그 위젯만 [clockProvider]를 구독한다.
final hourClockProvider = Provider<DateTime>((ref) {
  return ref.watch(
    clockProvider.select((c) {
      final n = c.value ?? DateTime.now();
      return DateTime(n.year, n.month, n.day, n.hour);
    }),
  );
});

/// 날짜가 바뀔 때만 바뀌는 오늘 날짜(자정).
final todayProvider = Provider<DateTime>((ref) {
  final h = ref.watch(hourClockProvider);
  return DateTime(h.year, h.month, h.day);
});
