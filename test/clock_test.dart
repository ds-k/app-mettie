import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettie/ui/view_models/dashboard_view_model.dart';

// 매분 시계가 화면 전체를 다시 그리지 않도록, 시·날짜 provider는 그 단위가 바뀔 때만 알린다.
void main() {
  test('정시·날짜 provider는 분이 바뀌어도 알리지 않는다', () async {
    final ticks = StreamController<DateTime>();
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWith((ref) => ticks.stream)],
    );
    addTearDown(container.dispose);
    addTearDown(ticks.close);

    final hours = <DateTime>[];
    final days = <DateTime>[];
    container.listen(hourClockProvider, (_, v) => hours.add(v));
    container.listen(todayProvider, (_, v) => days.add(v));

    Future<void> tick(DateTime t) async {
      ticks.add(t);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    await tick(DateTime(2026, 12, 16, 23, 58));
    await tick(DateTime(2026, 12, 16, 23, 59));
    expect(container.read(hourClockProvider), DateTime(2026, 12, 16, 23));
    final hoursBefore = hours.length;
    final daysBefore = days.length;

    await tick(DateTime(2026, 12, 16, 23, 59, 30));
    expect(hours.length, hoursBefore, reason: '같은 시 안에서는 알리지 않는다');
    expect(days.length, daysBefore);

    await tick(DateTime(2026, 12, 17, 0, 0));
    expect(hours.last, DateTime(2026, 12, 17, 0));
    expect(days.last, DateTime(2026, 12, 17));

    final daysAtMidnight = days.length;
    await tick(DateTime(2026, 12, 17, 1, 0));
    expect(hours.last, DateTime(2026, 12, 17, 1));
    expect(days.length, daysAtMidnight, reason: '날짜가 같으면 오늘 날짜는 그대로');
  });
}
