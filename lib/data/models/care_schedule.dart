/// 건강 일정 종류. DB에는 name(vaccine 등)을 그대로 저장한다.
enum CareKind {
  vaccine,
  deworm,
  medication,
  checkup,
  custom;

  static CareKind parse(String? value) => CareKind.values.firstWhere(
    (k) => k.name == value,
    orElse: () => CareKind.custom,
  );
}

/// 반복 건강 일정 (예방접종·구충·투약·진료). 테이블 care_schedules.
class CareSchedule {
  final String id;
  final String petId;
  final CareKind kind;
  final String title;

  /// null이면 한 번만 하는 일정
  final int? intervalDays;

  /// 날짜만 쓴다 (기기 시간대 자정)
  final DateTime nextDueOn;
  final String? notes;
  final bool active;

  const CareSchedule({
    required this.id,
    required this.petId,
    required this.kind,
    required this.title,
    required this.nextDueOn,
    this.intervalDays,
    this.notes,
    this.active = true,
  });

  factory CareSchedule.fromJson(Map<String, dynamic> json) => CareSchedule(
    id: json['id'] as String,
    petId: json['pet_id'] as String,
    kind: CareKind.parse(json['kind'] as String?),
    title: json['title'] as String,
    intervalDays: json['interval_days'] as int?,
    nextDueOn: DateTime.parse(json['next_due_on'] as String),
    notes: json['notes'] as String?,
    active: json['active'] as bool? ?? true,
  );

  /// 새로 만들 때는 id를 빼고 보낸다.
  Map<String, dynamic> toJson() => {
    'id': id,
    'pet_id': petId,
    'kind': kind.name,
    'title': title,
    'interval_days': intervalDays,
    'next_due_on': dateOnly(nextDueOn),
    'notes': notes,
    'active': active,
  };
}

/// 일정 완료 이력. 테이블 care_logs.
class CareLog {
  final String id;
  final String petId;
  final String? scheduleId;
  final CareKind kind;
  final String title;
  final DateTime doneOn;
  final String? writerId;
  final String? notes;

  const CareLog({
    required this.id,
    required this.petId,
    required this.kind,
    required this.title,
    required this.doneOn,
    this.scheduleId,
    this.writerId,
    this.notes,
  });

  factory CareLog.fromJson(Map<String, dynamic> json) => CareLog(
    id: json['id'] as String,
    petId: json['pet_id'] as String,
    scheduleId: json['schedule_id'] as String?,
    kind: CareKind.parse(json['kind'] as String?),
    title: json['title'] as String,
    doneOn: DateTime.parse(json['done_on'] as String),
    writerId: json['writer_id'] as String?,
    notes: json['notes'] as String?,
  );
}

/// DB date 칼럼 형식 (yyyy-MM-dd)
String dateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
