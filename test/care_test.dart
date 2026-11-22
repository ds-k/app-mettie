import 'package:flutter_test/flutter_test.dart';
import 'package:mettie/data/models/care_schedule.dart';
import 'package:mettie/domain/care.dart';

CareSchedule _s(
  DateTime due, {
  int? every,
  bool active = true,
  String id = 's',
}) => CareSchedule(
  id: id,
  petId: 'p',
  kind: CareKind.deworm,
  title: '외부 구충',
  nextDueOn: due,
  intervalDays: every,
  active: active,
);

void main() {
  final now = DateTime(2026, 11, 23, 21, 30);

  test('예정일까지 남은 날수는 시각과 무관하게 날짜로 센다', () {
    expect(daysUntil(DateTime(2026, 11, 24), now), 1);
    expect(daysUntil(DateTime(2026, 11, 23), now), 0);
    expect(daysUntil(DateTime(2026, 11, 20), now), -3);
  });

  test('기한 상태를 나눈다', () {
    expect(careDue(DateTime(2026, 11, 22), now), CareDue.overdue);
    expect(careDue(DateTime(2026, 11, 23), now), CareDue.today);
    expect(careDue(DateTime(2026, 11, 30), now), CareDue.soon);
    expect(careDue(DateTime(2026, 12, 1), now), CareDue.later);
  });

  test('오늘 챙길 것은 지났거나 7일 안의 진행 중 일정만, 예정일 순', () {
    final list = upcomingCare([
      _s(DateTime(2026, 11, 28), id: 'soon'),
      _s(DateTime(2026, 12, 14), id: 'later'),
      _s(DateTime(2026, 11, 1), id: 'overdue'),
      _s(DateTime(2026, 11, 23), id: 'done', active: false),
    ], now);
    expect(list.map((s) => s.id), ['overdue', 'soon']);
  });

  test('다음 예정일은 완료일 + 주기, 한 번만 하는 일정은 없음', () {
    expect(
      nextDueAfter(
        _s(DateTime(2026, 11, 20), every: 30),
        DateTime(2026, 11, 22),
      ),
      DateTime(2026, 12, 22),
    );
    expect(
      nextDueAfter(_s(DateTime(2026, 11, 20)), DateTime(2026, 11, 22)),
      isNull,
    );
  });

  test('날짜 칼럼 직렬화', () {
    expect(dateOnly(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
    final s = CareSchedule.fromJson({
      'id': 'a',
      'pet_id': 'p',
      'kind': 'vaccine',
      'title': '종합백신',
      'interval_days': 365,
      'next_due_on': '2026-12-14',
      'active': true,
    });
    expect(s.kind, CareKind.vaccine);
    expect(s.nextDueOn, DateTime(2026, 12, 14));
    expect(s.toJson()['next_due_on'], '2026-12-14');
  });
}
