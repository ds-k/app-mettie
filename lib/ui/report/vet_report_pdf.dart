import 'dart:math' as math;
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/models/record.dart';
import '../../domain/glucose.dart';
import '../../domain/vet_report.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../widgets/record_timeline.dart' show formatDose;

/// PDF에 넣을 폰트. pdf 패키지는 TrueType만 읽어서 Pretendard TTF를 따로 둔다.
/// 일본어 화면이면 가나·한자를 위해 fallback 폰트를 함께 넣는다.
class VetReportFonts {
  final pw.Font base;
  final pw.Font bold;
  final List<pw.Font> fallback;

  const VetReportFonts({
    required this.base,
    required this.bold,
    this.fallback = const [],
  });
}

// ─── 색: 메티 색을 쓰고, 배치 규칙은 Quiet Stage를 따른다 ─────────────────────
// 강조색(브랜드 블루)은 목표 범위 비율 숫자와 범위 안 측정점에만 쓴다.
const _ink = PdfColor.fromInt(0xFF020617);
const _charcoal = PdfColor.fromInt(0xFF334155);
const _slate = PdfColor.fromInt(0xFF64748B);
const _stone = PdfColor.fromInt(0xFF94A3B8);
const _hairline = PdfColor.fromInt(0xFFE2E8F0);
const _hairlineSoft = PdfColor.fromInt(0xFFF1F5F9);
const _brand = PdfColor.fromInt(0xFF139CE1);
const _brandDeep = PdfColor.fromInt(0xFF0284C7);
const _brandLine = PdfColor.fromInt(0xFF9AD6F3); // 브랜드 블루 45% (흰 바탕)
const _bandFill = PdfColor.fromInt(0xFFE6FBF0); // 범위 안 초록 옅은 띠
const _bandEdge = PdfColor.fromInt(0xFFB7EBD0);
const _ok = PdfColor.fromInt(0xFF059669);
const _warn = PdfColor.fromInt(0xFFD97706);
const _error = PdfColor.fromInt(0xFFE11D48);
const _severe = PdfColor.fromInt(0xFFB91C1C);

PdfColor _statusColor(GlucoseStatus s) => switch (s) {
  GlucoseStatus.hypo => _error,
  GlucoseStatus.low => _warn,
  GlucoseStatus.inRange => _brand,
  GlucoseStatus.high => _warn,
  GlucoseStatus.veryHigh => _severe,
};

/// 분포 막대 색. 범위 안은 초록으로 보여 줘야 한눈에 "좋음"으로 읽힌다.
PdfColor _distributionColor(GlucoseStatus s) => switch (s) {
  GlucoseStatus.inRange => _ok,
  _ => _statusColor(s),
};

/// 수의사용 리포트 PDF를 만든다. 화면 언어([l])로 쓰고, 값은 [report]에서만 가져온다.
Future<Uint8List> buildVetReportPdf(
  VetReport report,
  AppLocalizations l, {
  required VetReportFonts fonts,
  DateTime? createdAt,
}) async {
  final doc = pw.Document(
    title: l.reportTitle(report.pet.name),
    author: 'Mettie',
    creator: 'Mettie',
  );
  final b = _ReportBuilder(report, l, createdAt ?? report.to);

  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 34, 36, 30),
        theme: pw.ThemeData.withFont(
          base: fonts.base,
          bold: fonts.bold,
          fontFallback: fonts.fallback,
        ),
      ),
      footer: b.footer,
      build: (context) => b.build(),
    ),
  );
  return doc.save();
}

class _ReportBuilder {
  final VetReport r;
  final AppLocalizations l;
  final DateTime createdAt;

  _ReportBuilder(this.r, this.l, this.createdAt);

  String get _loc => l.localeName;
  String _date(DateTime d) => DateFormat.yMMMd(_loc).format(d);
  String _md(DateTime d) => DateFormat.Md(_loc).format(d);
  String _hm(DateTime d) => DateFormat('HH:mm').format(d);

  // ─── 글자 (Quiet Stage 크기 단계를 종이에 맞게 줄였다) ─────────────────────
  static const _display = pw.TextStyle(
    fontSize: 19,
    fontWeight: pw.FontWeight.bold,
    color: _ink,
    letterSpacing: -0.3,
  );
  static const _heading = pw.TextStyle(
    fontSize: 11.5,
    fontWeight: pw.FontWeight.bold,
    color: _ink,
  );
  static const _body = pw.TextStyle(fontSize: 9, color: _charcoal);
  static const _value = pw.TextStyle(
    fontSize: 9.5,
    color: _ink,
    fontWeight: pw.FontWeight.bold,
  );
  static const _secondary = pw.TextStyle(fontSize: 8, color: _slate);
  static const _caption = pw.TextStyle(fontSize: 7.5, color: _slate);

  pw.Widget footer(pw.Context context) => pw.Container(
    padding: const pw.EdgeInsets.only(top: 8),
    decoration: const pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _hairline, width: 0.6)),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: pw.Text(l.reportFooter, style: _caption)),
        pw.SizedBox(width: 12),
        pw.Text(
          l.reportPage(context.pageNumber, context.pagesCount),
          style: _caption,
        ),
      ],
    ),
  );

  List<pw.Widget> build() => [
    _header(),
    pw.SizedBox(height: 14),
    _patient(),
    _divider(),
    if (r.hasGlucose || r.hasCgm) ...[
      if (r.hasGlucose) ...[_hero(), pw.SizedBox(height: 14)],
      if (r.hasCgm) ...[_cgmSummary(), pw.SizedBox(height: 14)],
      _section(l.reportCurveTitle, l.reportCurveHint),
      pw.SizedBox(height: 6),
      _CurveChart(r, l).build(),
      pw.SizedBox(height: 16),
      _section(l.reportTimeOfDayTitle, l.reportTimeOfDayHint),
      pw.SizedBox(height: 6),
      _TimeOfDayChart(r).build(),
      _divider(),
    ] else ...[
      pw.Text(l.trendsNoGlucose, style: _body),
      _divider(),
    ],
    _dosesWeightObservations(),
    if (r.daily.isNotEmpty) ...[_divider(), ..._dailyTable()],
    if (r.notes.isNotEmpty) ...[_divider(), ..._notes()],
  ];

  /// 리브레 연속 혈당 한 줄 요약 (15분 간격이라 목표 범위 비율이 곧 시간 비율).
  pw.Widget _cgmSummary() => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _section(l.reportCgmTitle, l.reportCgmHint),
      pw.SizedBox(height: 4),
      pw.Text(
        l.reportCgmLine(
          (r.cgmDistribution.timeInRange * 100).round(),
          r.cgmAverage!,
          r.cgmLowest!,
          r.cgmHighest!,
          r.cgm.length,
        ),
        style: _body,
      ),
    ],
  );

  pw.Widget _divider() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 14),
    child: pw.Container(height: 0.6, color: _hairline),
  );

  pw.Widget _section(String title, [String? hint]) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(title, style: _heading),
      if (hint != null) ...[
        pw.SizedBox(height: 2),
        pw.Text(hint, style: _secondary),
      ],
    ],
  );

  // ─── 머리 ───────────────────────────────────────────────────────────────
  pw.Widget _header() => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.end,
    children: [
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(l.reportBrand, style: _caption),
            pw.SizedBox(height: 4),
            pw.Text(l.reportTitle(r.pet.name), style: _display),
            pw.SizedBox(height: 3),
            pw.Text(
              l.reportPeriod(_date(r.from), _date(r.to), r.days),
              style: _body,
            ),
          ],
        ),
      ),
      pw.Text(l.reportCreated(_date(createdAt)), style: _caption),
    ],
  );

  // ─── 기본 정보 ──────────────────────────────────────────────────────────
  pw.Widget _patient() {
    final pet = r.pet;
    final sex = switch (pet.sex) {
      'male' => pet.isNeutered ? l.sexMaleNeutered : l.sexMale,
      'female' => pet.isNeutered ? l.sexFemaleSpayed : l.sexFemale,
      _ => null,
    };
    final age = pet.dateOfBirth == null
        ? null
        : r.to.difference(pet.dateOfBirth!).inDays ~/ 365;
    final weight = r.weightLast?.weightKg ?? pet.weightKg;
    final species = pet.isCat ? l.speciesCat : l.speciesDog;
    final insulin = [
      if (pet.insulinType != null) insulinDisplayName(l, pet.insulinType!),
      ?pet.insulinConcentration,
      if (pet.insulinUnitIu != null) '${formatDose(pet.insulinUnitIu!)}U',
    ].join(' · ');
    final diagnosis = [
      ?pet.diagnosis,
      if (pet.diagnosedAt != null) l.diagnosedOn(_date(pet.diagnosedAt!)),
    ].join(' · ');

    final facts = <(String, String)>[
      (
        l.reportSpecies,
        pet.breed == null ? species : '$species · ${pet.breed}',
      ),
      if (sex != null) (l.reportSex, sex),
      if (age != null) (l.reportAge, l.ageYears(age)),
      if (weight != null) (l.reportWeight, '${weight.toStringAsFixed(2)} kg'),
      if (diagnosis.isNotEmpty) (l.reportDiagnosis, diagnosis),
      if (insulin.isNotEmpty) (l.reportInsulin, insulin),
      if (pet.dosingTimes.isNotEmpty)
        (l.reportDosingTimes, pet.dosingTimes.join(' · ')),
      (l.reportTarget, '${r.range.min}–${r.range.max} mg/dL'),
      (l.reportHypoLine, '< ${r.range.hypo} mg/dL'),
      if (pet.glucoseMeter?.isNotEmpty ?? false)
        (l.reportMeter, pet.glucoseMeter!),
    ];

    return pw.Wrap(
      spacing: 0,
      runSpacing: 8,
      children: [
        for (final (label, value) in facts)
          pw.SizedBox(
            width: 523 / 3,
            child: pw.Padding(
              padding: const pw.EdgeInsets.only(right: 12),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(label, style: _caption),
                  pw.SizedBox(height: 2),
                  pw.Text(value, style: _value),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// 범위 밖 값만 상태 색으로, 범위 안은 기본 글자색으로.
  PdfColor _emphasis(Record g) => switch (r.range.classify(g.glucoseValue!)) {
    GlucoseStatus.inRange => _ink,
    final st => _statusColor(st),
  };

  // ─── 한눈에: 목표 범위 비율 하나만 크게 ───────────────────────────────────
  pw.Widget _hero() {
    final s = r.summary;
    final tir = (r.distribution.timeInRange * 100).round();
    String reading(Record record) =>
        '${record.glucoseValue} · ${_md(record.recordedAt)} ${_hm(record.recordedAt)}';

    pw.Widget stat(String label, String value, {PdfColor color = _ink}) =>
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label, style: _caption),
            pw.SizedBox(height: 2),
            pw.Text(value, style: _value.copyWith(color: color)),
          ],
        );

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(l.reportTir, style: _secondary),
                pw.Text(
                  '$tir%',
                  style: const pw.TextStyle(
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                    color: _brandDeep,
                    letterSpacing: -0.5,
                  ),
                ),
                pw.Text(l.tirReadings(r.distribution.total), style: _caption),
              ],
            ),
            pw.SizedBox(width: 28),
            pw.Expanded(
              child: pw.Wrap(
                spacing: 22,
                runSpacing: 8,
                children: [
                  stat(l.summaryAverage, '${s.average!.round()} mg/dL'),
                  stat(
                    l.summaryLowest,
                    reading(s.lowest!),
                    color: _emphasis(s.lowest!),
                  ),
                  stat(
                    l.summaryHighest,
                    reading(s.highest!),
                    color: _emphasis(s.highest!),
                  ),
                  stat(
                    l.glucoseHypo,
                    l.reportCount(r.hypoCount),
                    color: r.hypoCount > 0 ? _error : _ink,
                  ),
                  stat(
                    l.glucoseVeryHigh,
                    l.reportCount(r.veryHighCount),
                    color: r.veryHighCount > 0 ? _severe : _ink,
                  ),
                ],
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        _distributionBar(),
      ],
    );
  }

  pw.Widget _distributionBar() {
    final d = r.distribution;
    final order = [
      GlucoseStatus.hypo,
      GlucoseStatus.low,
      GlucoseStatus.inRange,
      GlucoseStatus.high,
      GlucoseStatus.veryHigh,
    ];
    final present = order.where((s) => d.counts[s]! > 0).toList();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.ClipRRect(
          horizontalRadius: 3,
          verticalRadius: 3,
          child: pw.SizedBox(
            height: 7,
            child: pw.Row(
              children: [
                for (final (i, s) in present.indexed)
                  pw.Expanded(
                    flex: d.counts[s]!,
                    child: pw.Container(
                      margin: pw.EdgeInsets.only(
                        right: i == present.length - 1 ? 0 : 1,
                      ),
                      color: _distributionColor(s),
                    ),
                  ),
              ],
            ),
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Wrap(
          spacing: 12,
          runSpacing: 3,
          children: [
            for (final s in order)
              pw.Row(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Container(
                    width: 6,
                    height: 6,
                    decoration: pw.BoxDecoration(
                      color: _distributionColor(s),
                      borderRadius: pw.BorderRadius.circular(1.5),
                    ),
                  ),
                  pw.SizedBox(width: 4),
                  pw.Text(
                    '${glucoseStatusLabel(l, s)} ${(d.ratio(s) * 100).round()}%',
                    style: _caption,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  // ─── 투여 · 체중 · 증상 ─────────────────────────────────────────────────
  pw.Widget _dosesWeightObservations() {
    final d = r.doses;
    final w0 = r.weightFirst, w1 = r.weightLast;
    String pct(double a, double b) {
      final p = (b - a) / a * 100;
      return '${p >= 0 ? '+' : ''}${p.toStringAsFixed(1)}%';
    }

    pw.Widget col(String title, List<pw.Widget> children) => pw.Expanded(
      child: pw.Padding(
        padding: const pw.EdgeInsets.only(right: 16),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: _heading),
            pw.SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        col(l.reportDoses, [
          if (d.total == 0)
            pw.Text('–', style: _body)
          else ...[
            pw.Text(
              l.reportDoseCounts(d.given, d.partial, d.skipped),
              style: _body.copyWith(color: d.skipped > 0 ? _warn : _charcoal),
            ),
            if (d.averageDose != null) ...[
              pw.SizedBox(height: 3),
              pw.Text(
                l.reportDoseRange(
                  formatDose(double.parse(d.averageDose!.toStringAsFixed(1))),
                  formatDose(d.minDose!),
                  formatDose(d.maxDose!),
                ),
                style: _secondary,
              ),
            ],
          ],
        ]),
        col(l.reportWeight, [
          if (w0 == null)
            pw.Text('–', style: _body)
          else if (identical(w0, w1))
            pw.Text('${w0.weightKg!.toStringAsFixed(2)} kg', style: _body)
          else
            pw.Text(
              l.reportWeightChange(
                w0.weightKg!.toStringAsFixed(2),
                w1!.weightKg!.toStringAsFixed(2),
                pct(w0.weightKg!, w1.weightKg!),
              ),
              style: _body,
            ),
        ]),
        col(l.reportObservations, [
          if (r.observations.isEmpty)
            pw.Text(l.reportNoObservations, style: _secondary)
          else
            for (final e in r.observations.entries.take(8))
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text(observationLabel(l, e.key), style: _body),
                    ),
                    pw.Text(l.reportCount(e.value), style: _secondary),
                  ],
                ),
              ),
        ]),
      ],
    );
  }

  // ─── 날짜별 표 ──────────────────────────────────────────────────────────
  List<pw.Widget> _dailyTable() {
    const cell = pw.EdgeInsets.symmetric(vertical: 4, horizontal: 0);
    pw.Widget head(String t) => pw.Padding(
      padding: cell,
      child: pw.Text(t, style: _caption),
    );

    pw.Widget glucoseCell(ReportDay day) => pw.Padding(
      padding: cell,
      child: pw.RichText(
        text: pw.TextSpan(
          style: _body,
          children: [
            for (final (i, g) in day.glucose.indexed) ...[
              if (i > 0) const pw.TextSpan(text: '   '),
              pw.TextSpan(text: '${_hm(g.recordedAt)} ', style: _secondary),
              pw.TextSpan(
                text: '${g.glucoseValue}',
                style: pw.TextStyle(
                  color: _emphasis(g),
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
            if (day.glucose.isEmpty)
              const pw.TextSpan(text: '–', style: _secondary),
          ],
        ),
      ),
    );

    pw.Widget doseCell(ReportDay day) => pw.Padding(
      padding: cell,
      child: pw.Text(
        day.doses.isEmpty
            ? '–'
            : day.doses
                  .map(
                    (d) => d.injectionStatus == 'skipped'
                        ? '${_hm(d.recordedAt)} ${injectionStatusLabel(l, 'skipped')}'
                        : '${_hm(d.recordedAt)} ${d.insulinDose == null ? '' : '${formatDose(d.insulinDose!)}U'}'
                              .trim(),
                  )
                  .join('\n'),
        style: _body,
      ),
    );

    return [
      _section(l.reportDaily),
      pw.SizedBox(height: 6),
      pw.Table(
        columnWidths: const {
          0: pw.FixedColumnWidth(48),
          1: pw.FlexColumnWidth(5),
          2: pw.FixedColumnWidth(54),
          3: pw.FixedColumnWidth(82),
        },
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: _hairlineSoft, width: 0.6),
          bottom: pw.BorderSide(color: _hairlineSoft, width: 0.6),
        ),
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: _hairline, width: 0.6),
              ),
            ),
            repeat: true,
            children: [
              head(l.reportColDate),
              head(l.reportColGlucose),
              head(l.reportColRange),
              head(l.reportColDose),
            ],
          ),
          for (final day in r.daily)
            pw.TableRow(
              verticalAlignment: pw.TableCellVerticalAlignment.top,
              children: [
                pw.Padding(
                  padding: cell,
                  child: pw.Text(
                    DateFormat.MEd(_loc).format(day.date),
                    style: _value.copyWith(fontSize: 8.5),
                  ),
                ),
                glucoseCell(day),
                pw.Padding(
                  padding: cell,
                  child: pw.Text(
                    day.lowest == null ? '–' : '${day.lowest}–${day.highest}',
                    style: _body,
                  ),
                ),
                doseCell(day),
              ],
            ),
        ],
      ),
    ];
  }

  // ─── 메모 ───────────────────────────────────────────────────────────────
  List<pw.Widget> _notes() => [
    _section(l.reportNotes),
    pw.SizedBox(height: 6),
    for (final n in r.notes)
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 70,
              child: pw.Text(
                '${_md(n.recordedAt)} ${_hm(n.recordedAt)}',
                style: _secondary,
              ),
            ),
            pw.Expanded(child: pw.Text(n.notes!.trim(), style: _body)),
          ],
        ),
      ),
  ];
}

// ─── 그래프 공통 ─────────────────────────────────────────────────────────────
const _chartWidth = 523.0;
const _axisLabel = pw.TextStyle(fontSize: 7, color: _stone);

/// y축 최대값: 400이 기본, 그보다 높은 값이 있으면 50 단위로 올린다.
double _yMax(VetReport r) {
  final hi = math.max(r.summary.highest?.glucoseValue ?? 0, r.cgmHighest ?? 0);
  return math.max(400, ((hi + 30) / 50).ceil() * 50).toDouble().clamp(400, 650);
}

/// 점들을 지나는 단조 3차 곡선(Fritsch–Carlson)을 경로에 더한다.
/// 이웃한 두 측정값 사이에서 곡선이 두 값의 범위를 벗어나지 않아,
/// 실제로 없던 고점이나 저점이 그려지지 않는다.
void _monotonePath(PdfGraphics c, List<PdfPoint> p) {
  if (p.isEmpty) return;
  c.moveTo(p.first.x, p.first.y);
  final n = p.length;
  if (n == 1) return;
  final h = [for (var i = 0; i < n - 1; i++) p[i + 1].x - p[i].x];
  final d = [
    for (var i = 0; i < n - 1; i++)
      h[i] > 1e-6 ? (p[i + 1].y - p[i].y) / h[i] : 0.0,
  ];
  final m = List<double>.filled(n, 0);
  m[0] = d[0];
  m[n - 1] = d[n - 2];
  for (var i = 1; i < n - 1; i++) {
    if (d[i - 1] * d[i] <= 0 || h[i - 1] <= 1e-6 || h[i] <= 1e-6) continue;
    final w1 = 2 * h[i] + h[i - 1], w2 = h[i] + 2 * h[i - 1];
    m[i] = (w1 + w2) / (w1 / d[i - 1] + w2 / d[i]);
  }
  for (var i = 0; i < n - 1; i++) {
    if (h[i] <= 1e-6) {
      c.lineTo(p[i + 1].x, p[i + 1].y);
      continue;
    }
    final t = h[i] / 3;
    c.curveTo(
      p[i].x + t,
      p[i].y + m[i] * t,
      p[i + 1].x - t,
      p[i + 1].y - m[i + 1] * t,
      p[i + 1].x,
      p[i + 1].y,
    );
  }
}

/// 그래프 바탕: 가로 눈금선, 목표 범위 띠, 저혈당 점선.
void _paintGrid(
  PdfGraphics c, {
  required double x0,
  required double x1,
  required double Function(double) y,
  required double yMax,
  required GlucoseRange range,
}) {
  c
    ..setFillColor(_bandFill)
    ..drawRect(
      x0,
      y(range.min.toDouble()),
      x1 - x0,
      y(range.max.toDouble()) - y(range.min.toDouble()),
    )
    ..fillPath();
  c
    ..setStrokeColor(_bandEdge)
    ..setLineWidth(0.5)
    ..drawLine(x0, y(range.min.toDouble()), x1, y(range.min.toDouble()))
    ..drawLine(x0, y(range.max.toDouble()), x1, y(range.max.toDouble()))
    ..strokePath();

  c
    ..setStrokeColor(_hairline)
    ..setLineWidth(0.4);
  for (var v = 0.0; v <= yMax; v += 100) {
    c.drawLine(x0, y(v), x1, y(v));
  }
  c.strokePath();

  c
    ..saveContext()
    ..setStrokeColor(_error)
    ..setLineWidth(0.7)
    ..setLineDashPattern([2.5, 2])
    ..drawLine(x0, y(range.hypo.toDouble()), x1, y(range.hypo.toDouble()))
    ..strokePath()
    ..restoreContext();
}

void _paintDot(
  PdfGraphics c,
  double x,
  double y,
  GlucoseStatus s, {
  double r = 2.3,
}) {
  final radius = s == GlucoseStatus.hypo ? r + 0.9 : r;
  c
    ..setFillColor(_statusColor(s))
    ..setStrokeColor(PdfColors.white)
    ..setLineWidth(0.7)
    ..drawEllipse(x, y, radius, radius)
    ..fillAndStrokePath();
}

List<pw.Widget> _yLabels(
  double height,
  double Function(double) y,
  double yMax,
) => [
  for (var v = 0.0; v <= yMax; v += 100)
    pw.Positioned(
      left: 0,
      top: height - y(v) - 4.5,
      child: pw.SizedBox(
        width: 22,
        child: pw.Text(
          v.toInt().toString(),
          style: _axisLabel,
          textAlign: pw.TextAlign.right,
        ),
      ),
    ),
];

/// 기간 전체 혈당 곡선 + 아래 투여 막대.
class _CurveChart {
  final VetReport r;
  final AppLocalizations l;
  _CurveChart(this.r, this.l);

  static const height = 190.0;
  static const x0 = 28.0;
  static const x1 = _chartWidth - 4;
  static const labelsBottom = 12.0;
  static const doseTop = 26.0; // 투여 막대 띠: labelsBottom ~ doseTop
  static const yTop = height - 4;

  pw.Widget build() {
    final yMax = _yMax(r);
    final start = r.from;
    final end = DateTime(r.to.year, r.to.month, r.to.day + 1);
    final span = end.difference(start).inMinutes.toDouble();
    double x(DateTime t) =>
        x0 + t.difference(start).inMinutes / span * (x1 - x0);
    double y(double v) =>
        doseTop + 6 + v.clamp(0, yMax) / yMax * (yTop - doseTop - 6);

    final glucose = r.glucoseRecords;
    final doses = r.records
        .where((e) => e.injectionStatus != null || e.insulinDose != null)
        .toList();
    final step = r.days <= 7 ? 1 : (r.days <= 14 ? 2 : 5);

    return pw.SizedBox(
      width: _chartWidth,
      height: height,
      child: pw.Stack(
        children: [
          pw.CustomPaint(
            size: const PdfPoint(_chartWidth, height),
            painter: (c, size) {
              _paintGrid(c, x0: x0, x1: x1, y: y, yMax: yMax, range: r.range);

              // 날짜 경계 (아주 옅게)
              c
                ..setStrokeColor(_hairlineSoft)
                ..setLineWidth(0.4);
              for (var i = 1; i < r.days; i++) {
                final dx = x(DateTime(start.year, start.month, start.day + i));
                c.drawLine(dx, y(0), dx, yTop);
              }
              c.strokePath();

              // 선: 36시간 넘게 비면 끊는다
              c
                ..setStrokeColor(_brandLine)
                ..setLineWidth(0.9)
                ..setLineJoin(PdfLineJoin.round)
                ..setLineCap(PdfLineCap.round);
              // 측정값을 지나는 부드러운 곡선 (실제 값보다 위아래로 넘치지 않음)
              var run = <PdfPoint>[];
              for (var i = 0; i < glucose.length; i++) {
                final g = glucose[i];
                final gap =
                    i > 0 &&
                    g.recordedAt.difference(glucose[i - 1].recordedAt).inHours >
                        36;
                if (gap) {
                  _monotonePath(c, run);
                  run = <PdfPoint>[];
                }
                run.add(
                  PdfPoint(x(g.recordedAt), y(g.glucoseValue!.toDouble())),
                );
              }
              _monotonePath(c, run);
              c.strokePath();

              // 리브레 연속 혈당: 진한 선. 1시간 넘게 비면 끊는다
              if (r.hasCgm) {
                c
                  ..setStrokeColor(_brand)
                  ..setLineWidth(0.8);
                var cgmRun = <PdfPoint>[];
                for (var i = 0; i < r.cgm.length; i++) {
                  final p = r.cgm[i];
                  if (i > 0 &&
                      p.recordedAt.difference(r.cgm[i - 1].recordedAt).inMinutes >
                          60) {
                    _monotonePath(c, cgmRun);
                    cgmRun = <PdfPoint>[];
                  }
                  cgmRun.add(
                    PdfPoint(x(p.recordedAt), y(p.valueMgdl.toDouble())),
                  );
                }
                _monotonePath(c, cgmRun);
                c.strokePath();
              }

              for (final g in glucose) {
                _paintDot(
                  c,
                  x(g.recordedAt),
                  y(g.glucoseValue!.toDouble()),
                  r.range.classify(g.glucoseValue!),
                );
              }

              // 투여 막대: 투여는 채운 막대, 생략은 빈 막대
              for (final d in doses) {
                final dx = x(d.recordedAt);
                final skipped = d.injectionStatus == 'skipped';
                c
                  ..setLineWidth(0.7)
                  ..setFillColor(skipped ? PdfColors.white : _brand)
                  ..setStrokeColor(skipped ? _warn : _brand)
                  ..drawRRect(dx - 1.2, labelsBottom + 2, 2.4, 9, 1, 1);
                skipped ? c.strokePath() : c.fillPath();
              }
            },
          ),
          ..._yLabels(height, y, yMax),
          pw.Positioned(
            left: 0,
            top: height - labelsBottom - 11,
            child: pw.Text('U', style: _axisLabel),
          ),
          for (var i = 0; i < r.days; i += step)
            pw.Positioned(
              left: x(DateTime(start.year, start.month, start.day + i)) + 2,
              top: height - labelsBottom + 2,
              child: pw.Text(
                DateFormat.Md(
                  l.localeName,
                ).format(DateTime(start.year, start.month, start.day + i)),
                style: _axisLabel,
              ),
            ),
        ],
      ),
    );
  }
}

/// 모든 날의 측정값을 하루 24시간 위에 겹친다. 투여 시각에 세로 점선.
/// 투여 뒤 언제 가장 낮아지는지(nadir)를 보기 좋다.
class _TimeOfDayChart {
  final VetReport r;
  _TimeOfDayChart(this.r);

  static const height = 150.0;
  static const x0 = 28.0;
  static const x1 = _chartWidth - 4;
  static const labelsBottom = 12.0;
  static const yTop = height - 4;

  pw.Widget build() {
    final yMax = _yMax(r);
    double x(double minutes) => x0 + minutes / (24 * 60) * (x1 - x0);
    double y(double v) =>
        labelsBottom + 4 + v.clamp(0, yMax) / yMax * (yTop - labelsBottom - 4);

    final dosing = [for (final t in r.pet.dosingTimes) ?_parseMinutes(t)];

    return pw.SizedBox(
      width: _chartWidth,
      height: height,
      child: pw.Stack(
        children: [
          pw.CustomPaint(
            size: const PdfPoint(_chartWidth, height),
            painter: (c, size) {
              _paintGrid(c, x0: x0, x1: x1, y: y, yMax: yMax, range: r.range);

              c
                ..saveContext()
                ..setStrokeColor(_brand)
                ..setLineWidth(0.6)
                ..setLineDashPattern([1.5, 2]);
              for (final m in dosing) {
                c.drawLine(x(m.toDouble()), y(0), x(m.toDouble()), yTop);
              }
              c
                ..strokePath()
                ..restoreContext();

              for (final g in r.glucoseRecords) {
                final m = g.recordedAt.hour * 60 + g.recordedAt.minute;
                _paintDot(
                  c,
                  x(m.toDouble()),
                  y(g.glucoseValue!.toDouble()),
                  r.range.classify(g.glucoseValue!),
                  r: 2,
                );
              }
            },
          ),
          ..._yLabels(height, y, yMax),
          for (var h = 0; h <= 24; h += 3)
            pw.Positioned(
              left: x(h * 60.0) - (h == 24 ? 20 : (h == 0 ? 0 : 9)),
              top: height - labelsBottom + 2,
              child: pw.Text(
                '${h.toString().padLeft(2, '0')}:00',
                style: _axisLabel,
              ),
            ),
        ],
      ),
    );
  }

  static int? _parseMinutes(String hhmm) {
    final p = hhmm.split(':');
    if (p.length < 2) return null;
    final h = int.tryParse(p[0]), m = int.tryParse(p[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }
}
