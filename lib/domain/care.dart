import '../data/models/care_schedule.dart';

/// 이 날수 안에 예정된 일정은 "곧"으로 보여 준다.
const int kCareSoonDays = 7;

enum CareDue { overdue, today, soon, later }

/// 오늘 기준 예정일까지 남은 날수. 지났으면 음수.
int daysUntil(DateTime dueOn, DateTime now) {
  // 서머타임이 있는 시간대에서도 날짜 차이가 정수로 나오도록 UTC 날짜로 계산
  final due = DateTime.utc(dueOn.year, dueOn.month, dueOn.day);
  return due.difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}

CareDue careDue(DateTime dueOn, DateTime now) {
  final d = daysUntil(dueOn, now);
  if (d < 0) return CareDue.overdue;
  if (d == 0) return CareDue.today;
  if (d <= kCareSoonDays) return CareDue.soon;
  return CareDue.later;
}

/// 홈 "오늘 챙길 것"에 올릴 일정: 지났거나 [kCareSoonDays]일 안에 예정된 것, 예정일 순.
List<CareSchedule> upcomingCare(
  Iterable<CareSchedule> schedules,
  DateTime now,
) {
  final list = schedules
      .where((s) => s.active && careDue(s.nextDueOn, now) != CareDue.later)
      .toList();
  list.sort((a, b) => a.nextDueOn.compareTo(b.nextDueOn));
  return list;
}

/// 완료했을 때 다음 예정일. 한 번만 하는 일정이면 null. 서버 complete_care와 같은 규칙이다.
DateTime? nextDueAfter(CareSchedule s, DateTime doneOn) {
  final days = s.intervalDays;
  if (days == null) return null;
  return DateTime(doneOn.year, doneOn.month, doneOn.day + days);
}

/// 예정일 알림 시각 (그날 오전 9시, 기기 시간대).
const int kCareReminderHour = 9;

/// 기기에 예약할 알림: 아직 오지 않은 예정일 알림만, 이른 순으로 [max]개.
/// iOS는 앱당 예약 알림을 64개까지만 보관하므로 그보다 적게 잡는다.
List<(DateTime, T)> careRemindersToSchedule<T>(
  Iterable<(CareSchedule, T)> items,
  DateTime now, {
  int max = 50,
}) {
  final out = <(DateTime, T)>[];
  for (final (s, extra) in items) {
    final d = s.nextDueOn;
    final at = DateTime(d.year, d.month, d.day, kCareReminderHour);
    if (s.active && at.isAfter(now)) out.add((at, extra));
  }
  out.sort((a, b) => a.$1.compareTo(b.$1));
  return out.take(max).toList();
}
