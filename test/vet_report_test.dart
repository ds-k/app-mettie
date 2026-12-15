import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mettie/data/models/pet.dart';
import 'package:mettie/data/models/record.dart';
import 'package:mettie/domain/vet_report.dart';
import 'package:mettie/l10n/app_localizations.dart';
import 'package:mettie/ui/report/vet_report_pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Pet _pet() => Pet(
  id: 'p',
  familyId: 'f',
  name: '보리',
  species: 'cat',
  breed: '코리안 숏헤어',
  sex: 'male',
  isNeutered: true,
  dateOfBirth: DateTime(2016, 3, 1),
  diagnosis: '당뇨',
  diagnosedAt: DateTime(2026, 9, 2),
  insulinType: 'glargine',
  insulinUnitIu: 2,
  insulinConcentration: 'U-100',
  dosingTimes: const ['08:00', '20:00'],
  conditions: const ['diabetes'],
  glucoseMeter: 'AlphaTrak 3',
  weightKg: 5.2,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

var _n = 0;
Record _rec(
  DateTime at, {
  int? glucose,
  double? dose,
  String? status,
  double? weight,
  String? water,
  String? appetite,
  int vomit = 0,
  List<String>? tags,
  String? notes,
}) => Record(
  id: 'r${_n++}',
  petId: 'p',
  writerId: 'w',
  recordedAt: at,
  glucoseValue: glucose,
  insulinDose: dose,
  injectionStatus: status,
  weightKg: weight,
  waterIntake: water,
  appetite: appetite,
  vomitCount: vomit,
  symptomTags: tags,
  notes: notes,
  createdAt: at,
);

/// 하루 두 번 투여, 투여 뒤 5~7시간에 가장 낮아지는 고양이 곡선.
List<Record> _sampleRecords(DateTime now) {
  final out = <Record>[];
  final rnd = math.Random(7);
  for (var d = 0; d < 20; d++) {
    final day = DateTime(now.year, now.month, now.day - d);
    for (final h in [8, 20]) {
      final skipped = d == 3 && h == 20;
      out.add(
        _rec(
          day.add(Duration(hours: h)),
          glucose: 280 + rnd.nextInt(80),
          dose: skipped ? null : 2,
          status: skipped ? 'skipped' : 'given',
        ),
      );
      out.add(
        _rec(
          day.add(Duration(hours: h + 6)),
          glucose: d == 5 && h == 8 ? 64 : 120 + rnd.nextInt(70),
        ),
      );
    }
    if (d == 2) out.add(_rec(day.add(const Duration(hours: 22)), glucose: 430));
    if (d % 4 == 0) {
      out.add(_rec(day.add(const Duration(hours: 9)), weight: 5.2 - d * 0.01));
    }
  }
  out.add(
    _rec(
      DateTime(now.year, now.month, now.day - 1, 12),
      water: 'increased',
      vomit: 2,
      tags: const ['vomit', 'lethargy'],
      notes: '점심에 물을 평소보다 많이 마셨어요.',
    ),
  );
  out.add(
    _rec(
      DateTime(now.year, now.month, now.day - 5, 15),
      appetite: 'partial',
      notes: '저혈당 64. 꿀 조금 발라 주고 30분 뒤 110 회복.',
    ),
  );
  return out;
}

void main() {
  final now = DateTime(2026, 12, 15, 23, 0);

  group('observationCodes', () {
    test('구토는 횟수만큼, 같은 태그는 한 번만', () {
      final r = _rec(now, vomit: 2, tags: const ['vomit', 'lethargy']);
      expect(observationCodes(r).toList(), ['vomit', 'vomit', 'lethargy']);
    });
    test('예전 태그만 있는 구토는 태그로 센다', () {
      final r = _rec(now, tags: const ['vomit']);
      expect(observationCodes(r).toList(), ['vomit']);
    });
    test('물·식욕 칼럼을 코드로', () {
      final r = _rec(now, water: 'increased', appetite: 'anorexic');
      expect(observationCodes(r).toList(), ['drink_more', 'no_appetite']);
    });
  });

  group('DoseStats', () {
    test('상태 없이 용량만 있으면 투여로 본다', () {
      final s = DoseStats.of([
        _rec(now, dose: 2),
        _rec(now, dose: 1.5, status: 'partial'),
        _rec(now, status: 'skipped'),
      ]);
      expect((s.given, s.partial, s.skipped, s.total), (1, 1, 1, 3));
      expect(s.minDose, 1.5);
      expect(s.maxDose, 2);
      expect(s.averageDose, 1.75);
    });
  });

  group('VetReport.build', () {
    final records = _sampleRecords(now);
    final r = VetReport.build(
      pet: _pet(),
      allRecords: records,
      now: now,
      days: 14,
    );

    test('오늘을 포함한 14일만 담는다', () {
      expect(r.from, DateTime(2026, 12, 2));
      expect(r.records.every((e) => !e.recordedAt.isBefore(r.from)), isTrue);
      expect(r.daily.length, 14);
      expect(r.daily.first.date, DateTime(2026, 12, 15));
    });

    test('저혈당·아주 높음 횟수와 투여 통계', () {
      expect(r.hypoCount, 1);
      expect(r.veryHighCount, 1);
      expect(r.doses.skipped, 1);
      expect(r.doses.given, 27);
    });

    test('관찰은 많은 순, 메모는 시간순', () {
      expect(r.observations.keys.first, 'vomit');
      expect(r.observations['vomit'], 2);
      expect(r.notes.length, 2);
      expect(
        r.notes.first.recordedAt.isBefore(r.notes.last.recordedAt),
        isTrue,
      );
    });

    test('체중은 기간 안 처음과 마지막', () {
      expect(
        r.weightFirst!.recordedAt.isBefore(r.weightLast!.recordedAt),
        isTrue,
      );
    });
  });

  group('PDF', () {
    setUpAll(() async {
      await initializeDateFormatting();
    });

    for (final lang in ['ko', 'en']) {
      test('$lang 리포트를 만든다', () async {
        final l = lookupAppLocalizations(Locale(lang));
        final fonts = VetReportFonts(
          base: pw.Font.ttf(
            File(
              'assets/fonts/pdf/Pretendard-Regular.ttf',
            ).readAsBytesSync().buffer.asByteData(),
          ),
          bold: pw.Font.ttf(
            File(
              'assets/fonts/pdf/Pretendard-Bold.ttf',
            ).readAsBytesSync().buffer.asByteData(),
          ),
        );
        for (final days in kReportPeriods) {
          final report = VetReport.build(
            pet: _pet(),
            allRecords: _sampleRecords(now),
            now: now,
            days: days,
          );
          final bytes = await buildVetReportPdf(report, l, fonts: fonts);
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
          final out = Platform.environment['REPORT_PDF_OUT'];
          if (out != null) {
            File('$out/report-$lang-$days.pdf').writeAsBytesSync(bytes);
          }
        }
      });
    }

    test('혈당 기록이 없어도 만든다', () async {
      final l = lookupAppLocalizations(const Locale('ko'));
      final font = pw.Font.ttf(
        File(
          'assets/fonts/pdf/Pretendard-Regular.ttf',
        ).readAsBytesSync().buffer.asByteData(),
      );
      final report = VetReport.build(
        pet: _pet(),
        allRecords: const [],
        now: now,
        days: 7,
      );
      final bytes = await buildVetReportPdf(
        report,
        l,
        fonts: VetReportFonts(base: font, bold: font),
      );
      expect(bytes, isNotEmpty);
    });
  });
}
