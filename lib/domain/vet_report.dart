import '../data/models/cgm.dart';
import '../data/models/pet.dart';
import 'cgm.dart';
import '../data/models/record.dart';
import 'glucose.dart';

/// 수의사용 리포트 기간 (앱 PDF와 웹 공유 대시보드가 같은 값을 쓴다).
const kReportPeriods = [7, 14, 30];

/// 관찰 기록 한 건을 언어와 무관한 코드로 바꾼다. 표시 이름은 labels.dart에서 붙인다.
/// 구토는 횟수만큼 센다.
Iterable<String> observationCodes(Record r) sync* {
  if (r.waterIntake == 'increased') yield 'drink_more';
  if (r.waterIntake == 'decreased') yield 'drink_less';
  if (r.urination == 'polyuria') yield 'urinate_more';
  if (r.urination == 'decreased') yield 'urinate_less';
  if (r.appetite == 'partial') yield 'poor_appetite';
  if (r.appetite == 'anorexic') yield 'no_appetite';
  for (var i = 0; i < r.vomitCount; i++) {
    yield 'vomit';
  }
  if (r.stoolStatus == 'diarrhea') yield 'diarrhea';
  if (r.stoolStatus == 'constipation') yield 'constipation';
  for (final t in r.symptomTags ?? const <String>[]) {
    // 입력 화면의 공통 항목은 칼럼에 저장하지만, 예전 기록은 태그로 남아 있을 수 있다
    if (t == 'vomit' && r.vomitCount > 0) continue;
    yield t;
  }
}

/// 투여 기록 요약.
class DoseStats {
  final int given;
  final int partial;
  final int skipped;
  final double? averageDose;
  final double? minDose;
  final double? maxDose;

  const DoseStats({
    required this.given,
    required this.partial,
    required this.skipped,
    this.averageDose,
    this.minDose,
    this.maxDose,
  });

  int get total => given + partial + skipped;

  factory DoseStats.of(Iterable<Record> records) {
    var given = 0, partial = 0, skipped = 0;
    final doses = <double>[];
    for (final r in records) {
      final status =
          r.injectionStatus ?? (r.insulinDose != null ? 'given' : null);
      switch (status) {
        case 'given':
          given++;
        case 'partial':
          partial++;
        case 'skipped':
          skipped++;
        default:
          continue;
      }
      if (status != 'skipped' && r.insulinDose != null) {
        doses.add(r.insulinDose!);
      }
    }
    return DoseStats(
      given: given,
      partial: partial,
      skipped: skipped,
      averageDose: doses.isEmpty
          ? null
          : doses.reduce((a, b) => a + b) / doses.length,
      minDose: doses.isEmpty ? null : doses.reduce((a, b) => a < b ? a : b),
      maxDose: doses.isEmpty ? null : doses.reduce((a, b) => a > b ? a : b),
    );
  }
}

/// 하루치 표의 한 줄.
class ReportDay {
  final DateTime date;
  final List<Record> glucose; // 시간순
  final List<Record> doses; // 시간순
  final List<String> observations;

  const ReportDay(this.date, this.glucose, this.doses, this.observations);

  int? get lowest => glucose.isEmpty
      ? null
      : glucose.map((r) => r.glucoseValue!).reduce((a, b) => a < b ? a : b);
  int? get highest => glucose.isEmpty
      ? null
      : glucose.map((r) => r.glucoseValue!).reduce((a, b) => a > b ? a : b);
}

/// 수의사에게 보여 줄 기간 리포트. 앱 화면·PDF·테스트가 같은 값을 쓴다.
class VetReport {
  final Pet pet;
  final GlucoseRange range;
  final int days;
  final DateTime from;
  final DateTime to;
  final List<Record> records; // 기간 안, 시간순
  final GlucosePeriodSummary summary;
  final GlucoseDistribution distribution;
  final DoseStats doses;
  final Record? weightFirst;
  final Record? weightLast;
  final Map<String, int> observations; // 코드 → 횟수, 많은 순
  final List<Record> notes; // 메모가 있는 기록, 시간순
  final List<ReportDay> daily; // 최근 날짜부터

  /// 기간 안 연속 혈당(리브레), 시간순. 없으면 빈 목록
  final List<CgmReading> cgm;
  final GlucoseDistribution cgmDistribution;

  const VetReport._({
    required this.pet,
    required this.range,
    required this.days,
    required this.from,
    required this.to,
    required this.records,
    required this.summary,
    required this.distribution,
    required this.doses,
    required this.weightFirst,
    required this.weightLast,
    required this.observations,
    required this.notes,
    required this.daily,
    required this.cgm,
    required this.cgmDistribution,
  });

  List<Record> get glucoseRecords =>
      records.where((r) => r.glucoseValue != null).toList();

  int get hypoCount => distribution.counts[GlucoseStatus.hypo]!;
  int get veryHighCount => distribution.counts[GlucoseStatus.veryHigh]!;
  bool get hasGlucose => distribution.total > 0;
  bool get hasCgm => cgm.isNotEmpty;

  int? get cgmAverage => cgm.isEmpty
      ? null
      : (cgm.fold<int>(0, (s, r) => s + r.valueMgdl) / cgm.length).round();
  int? get cgmLowest => cgm.isEmpty
      ? null
      : cgm.map((r) => r.valueMgdl).reduce((a, b) => a < b ? a : b);
  int? get cgmHighest => cgm.isEmpty
      ? null
      : cgm.map((r) => r.valueMgdl).reduce((a, b) => a > b ? a : b);

  /// 오늘을 포함한 최근 [days]일. [allRecords]는 순서와 상관없다.
  factory VetReport.build({
    required Pet pet,
    required Iterable<Record> allRecords,
    required DateTime now,
    required int days,
    Iterable<CgmReading> cgm = const [],
  }) {
    final from = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1));
    final inPeriod =
        allRecords
            .where(
              (r) => !r.recordedAt.isBefore(from) && !r.recordedAt.isAfter(now),
            )
            .toList()
          ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    final range = GlucoseRange.forPet(pet);
    final cgmIn = cgmInRange(cgm, from, now);

    final weights = inPeriod.where((r) => r.weightKg != null).toList();

    final obs = <String, int>{};
    for (final r in inPeriod) {
      for (final c in observationCodes(r)) {
        obs[c] = (obs[c] ?? 0) + 1;
      }
    }
    final sortedObs = Map.fromEntries(
      obs.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );

    final daily = <ReportDay>[];
    for (var i = 0; i < days; i++) {
      final d = DateTime(now.year, now.month, now.day - i);
      final next = DateTime(d.year, d.month, d.day + 1);
      final ofDay = inPeriod
          .where(
            (r) => !r.recordedAt.isBefore(d) && r.recordedAt.isBefore(next),
          )
          .toList();
      if (ofDay.isEmpty) continue;
      daily.add(
        ReportDay(
          d,
          ofDay.where((r) => r.glucoseValue != null).toList(),
          ofDay
              .where((r) => r.injectionStatus != null || r.insulinDose != null)
              .toList(),
          [for (final r in ofDay) ...observationCodes(r)],
        ),
      );
    }

    return VetReport._(
      pet: pet,
      range: range,
      days: days,
      from: from,
      to: now,
      records: inPeriod,
      summary: GlucosePeriodSummary.of(allRecords, from, now),
      distribution: GlucoseDistribution.of(
        inPeriod
            .where((r) => r.glucoseValue != null)
            .map((r) => r.glucoseValue!),
        range,
      ),
      doses: DoseStats.of(inPeriod),
      weightFirst: weights.isEmpty ? null : weights.first,
      weightLast: weights.isEmpty ? null : weights.last,
      observations: sortedObs,
      notes: inPeriod
          .where((r) => r.notes?.trim().isNotEmpty ?? false)
          .toList(),
      daily: daily,
      cgm: cgmIn,
      cgmDistribution: GlucoseDistribution.of(
        cgmIn.map((r) => r.valueMgdl),
        range,
      ),
    );
  }
}
