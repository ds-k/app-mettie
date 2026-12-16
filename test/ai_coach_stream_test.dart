import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettie/data/models/pet.dart';
import 'package:mettie/data/repositories/ai_coach_repository.dart';
import 'package:mettie/ui/view_models/ai_coach_view_model.dart';
import 'package:mettie/ui/view_models/dashboard_view_model.dart';

/// 답변 이벤트를 테스트가 직접 흘려보내는 가짜 저장소
class _FakeAiRepo implements AiCoachRepository {
  final events = StreamController<AiEvent>();

  @override
  Future<AiQuota> quota() async => AiQuota(used: 0, limit: 10, consented: true);

  @override
  Future<void> setConsent(bool consent) async {}

  @override
  Stream<AiEvent> ask({
    required String petId,
    required List<({String role, String content})> history,
    required String locale,
  }) =>
      events.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _pet = Pet(
  id: 'p',
  familyId: 'f',
  name: 'Coco',
  species: 'cat',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  test('답변이 늘어나는 동안 앞선 말풍선의 메시지는 바뀌지 않는다', () async {
    final repo = _FakeAiRepo();
    final container = ProviderContainer(overrides: [
      aiCoachRepositoryProvider.overrideWithValue(repo),
      currentPetProvider.overrideWithValue(_pet),
    ]);
    addTearDown(container.dispose);

    final vm = container.read(aiCoachViewModelProvider.notifier);
    await vm.send('혈당이 어때요?', locale: 'ko');

    // 화면의 첫 말풍선(사용자 질문)과 마지막 말풍선(답변)이 각각 지켜보는 값
    var firstChanged = 0;
    var lastChanged = 0;
    container.listen(aiCoachViewModelProvider.select((s) => s.messages[0]), (_, _) => firstChanged++);
    container.listen(aiCoachViewModelProvider.select((s) => s.messages[1]), (_, _) => lastChanged++);

    for (final chunk in ['좋아', '지고 ', '있어요.']) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      repo.events.add(AiDelta(chunk));
      await Future<void>.delayed(Duration.zero);
    }
    repo.events.add(AiDone());
    await repo.events.close();
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(container.read(aiCoachViewModelProvider).messages[1].content, '좋아지고 있어요.');
    expect(lastChanged, greaterThan(0));
    expect(firstChanged, 0);
  });
}
