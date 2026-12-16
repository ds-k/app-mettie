import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettie/data/models/record.dart';
import 'package:mettie/data/repositories/record_repository.dart';
import 'package:mettie/l10n/l10n.dart';
import 'package:mettie/ui/widgets/record_detail_sheet.dart';

// 기록 상세 시트에서 밀어서 지운 뒤 Dismissible이 트리에 남지 않아야 한다.

class _FakeRecordRepository extends Fake implements RecordRepository {
  final deleted = <String>[];

  @override
  Future<void> deleteRecord(String id) async => deleted.add(id);
}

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
    repo = _FakeRecordRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [recordRepositoryProvider.overrideWithValue(repo)],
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
}
