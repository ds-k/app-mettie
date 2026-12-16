import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettie/data/models/pet.dart';
import 'package:mettie/data/models/record.dart';
import 'package:mettie/data/repositories/auth_repository.dart';
import 'package:mettie/data/repositories/record_repository.dart';
import 'package:mettie/l10n/l10n.dart';
import 'package:mettie/ui/view_models/dashboard_view_model.dart';
import 'package:mettie/ui/widgets/record_detail_sheet.dart';

// 기록 상세 시트: 밀어서 지운 뒤 Dismissible이 트리에 남지 않아야 하고,
// 메뉴에서 고치거나 지울 수 있어야 한다.

class _FakeRecordRepository extends Fake implements RecordRepository {
  final deleted = <String>[];
  final updates = <(String, Map<String, Object?>)>[];
  final Map<String, Record> byId = {};

  @override
  Future<void> deleteRecord(String id) async => deleted.add(id);

  @override
  Future<Record> updateRecord(String id, Map<String, Object?> changes) async {
    updates.add((id, changes));
    final old = byId[id]!;
    return old.copyWith(glucoseValue: changes['glucose_value'] as int?);
  }
}

final _pet = Pet(
  id: 'pet-1',
  familyId: 'f',
  name: '코코',
  species: 'cat',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

Record _record(String id, int glucose) => Record(
  id: id,
  petId: 'pet-1',
  writerId: 'user-1',
  recordedAt: DateTime(2026, 12, 16, 8),
  glucoseValue: glucose,
  glucoseType: 'pre_meal',
  createdAt: DateTime(2026, 12, 16, 8),
);

void main() {
  late _FakeRecordRepository repo;

  Future<void> openSheet(WidgetTester tester, List<Record> records) async {
    repo = _FakeRecordRepository()
      ..byId.addAll({for (final r in records) r.id: r});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recordRepositoryProvider.overrideWithValue(repo),
          currentPetProvider.overrideWithValue(_pet),
          currentUserProvider.overrideWithValue(null),
          recordsStreamProvider.overrideWith((ref) => Stream.value(records)),
        ],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showRecordDetailSheet(context, records),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> swipeDelete(WidgetTester tester, String value) async {
    await tester.drag(find.text(value), const Offset(-500, 0));
    await tester.pumpAndSettle();
    // 확인 대화상자의 삭제 버튼
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();
  }

  testWidgets('한 건을 지우면 그 줄만 빠지고 오류가 없다', (tester) async {
    await openSheet(tester, [_record('a', 123), _record('b', 321)]);
    expect(find.text('123'), findsOneWidget);

    await swipeDelete(tester, '123');

    expect(tester.takeException(), isNull);
    expect(repo.deleted, ['a']);
    expect(find.text('123'), findsNothing);
    expect(find.text('321'), findsOneWidget);
    expect(find.byType(RecordDetailSheet), findsOneWidget);
  });

  testWidgets('마지막 한 건을 지우면 시트가 닫힌다', (tester) async {
    await openSheet(tester, [_record('a', 123)]);

    await swipeDelete(tester, '123');

    expect(tester.takeException(), isNull);
    expect(repo.deleted, ['a']);
    expect(find.byType(RecordDetailSheet), findsNothing);
  });

  Future<void> openMenu(WidgetTester tester, String action) async {
    await tester.tap(find.byTooltip('기록 메뉴').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(action).last);
    await tester.pumpAndSettle();
  }

  testWidgets('메뉴에서 혈당을 고치면 바꾼 칸만 서버로 가고 시트에 바로 보인다', (tester) async {
    await openSheet(tester, [_record('a', 123)]);

    await openMenu(tester, '수정');
    expect(find.text('코코 기록 수정'), findsOneWidget);
    // 원래 값이 채워져 있다
    expect(find.widgetWithText(TextField, '123'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, '123'), '210');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '저장'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(repo.updates.single.$1, 'a');
    final patch = repo.updates.single.$2;
    expect(patch['glucose_value'], 210);
    expect(patch['glucose_type'], 'pre_meal');
    // 고친 종류가 아닌 칼럼은 보내지 않는다
    expect(patch.containsKey('insulin_dose'), isFalse);
    expect(patch.containsKey('writer_id'), isFalse);
    expect(find.text('210'), findsOneWidget);
    expect(find.byType(RecordDetailSheet), findsOneWidget);
  });

  testWidgets('범위 밖 혈당은 안내가 뜨고 저장할 수 없다', (tester) async {
    await openSheet(tester, [_record('a', 123)]);
    await openMenu(tester, '수정');

    await tester.enterText(find.widgetWithText(TextField, '123'), '5');
    await tester.pump();

    expect(find.text('20~750 사이로 입력해 주세요'), findsOneWidget);
    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '저장'),
    );
    expect(save.onPressed, isNull);
  });

  testWidgets('메뉴에서 지우면 확인 후 지우고 시트가 닫힌다', (tester) async {
    await openSheet(tester, [_record('a', 123)]);

    await openMenu(tester, '삭제');
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(repo.deleted, ['a']);
    expect(find.byType(RecordDetailSheet), findsNothing);
  });
}
