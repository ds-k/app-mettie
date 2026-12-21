import '../data/models/cgm.dart';
import '../data/models/record.dart';

/// mmol/L → mg/dL (포도당 분자량 기준)
const double kMgdlPerMmol = 18.016;

/// 연속 혈당이 이 시간보다 오래되면 "지금 값"으로 보여 주지 않는다.
const Duration kCgmFreshFor = Duration(minutes: 30);

/// 기간 안의 연속 혈당 (시간순).
List<CgmReading> cgmInRange(
  Iterable<CgmReading> readings,
  DateTime from,
  DateTime to,
) =>
    readings
        .where((r) => !r.recordedAt.isBefore(from) && !r.recordedAt.isAfter(to))
        .toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

/// 목표 범위 비율에 쓸 값. 연속 혈당이 있으면 그것만 쓴다 (15분 간격이라 시간 비율과 같다).
/// 없으면 손으로 잰 측정값을 쓴다.
({Iterable<int> values, bool fromCgm}) glucoseValuesForRange(
  Iterable<Record> records,
  Iterable<CgmReading> cgm,
  DateTime from,
  DateTime to,
) {
  final c = cgmInRange(cgm, from, to);
  if (c.isNotEmpty) return (values: c.map((r) => r.valueMgdl), fromCgm: true);
  return (
    values: records
        .where(
          (r) =>
              r.glucoseValue != null &&
              !r.recordedAt.isBefore(from) &&
              !r.recordedAt.isAfter(to),
        )
        .map((r) => r.glucoseValue!),
    fromCgm: false,
  );
}

/// 가장 최근 연속 혈당. [now]보다 [kCgmFreshFor] 넘게 오래됐으면 null.
CgmReading? freshCgm(Iterable<CgmReading> readings, DateTime now) {
  CgmReading? latest;
  for (final r in readings) {
    if (latest == null || r.recordedAt.isAfter(latest.recordedAt)) latest = r;
  }
  if (latest == null || now.difference(latest.recordedAt) > kCgmFreshFor) {
    return null;
  }
  return latest;
}

// ─── LibreView 파일 (CSV) ─────────────────────────────────────────────────────

class LibreViewImport {
  final List<CgmReading> readings; // 시간순, 같은 분은 하나
  final int skipped;

  const LibreViewImport(this.readings, this.skipped);

  DateTime? get first => readings.isEmpty ? null : readings.first.recordedAt;
  DateTime? get last => readings.isEmpty ? null : readings.last.recordedAt;
}

class LibreViewFormatException implements Exception {
  const LibreViewFormatException();
}

/// LibreView에서 받은 혈당 데이터 CSV를 읽는다.
///
/// 언어마다 제목은 달라도 열 순서는 같다: 0 기기, 1 일련번호, 2 기기 시각, 3 기록 종류,
/// 4 과거(15분) 혈당, 5 스캔 혈당. 기록 종류 0(과거)과 1(스캔)만 쓴다.
/// 시각은 기기 시각(로컬)이고, 날짜 순서(월-일/일-월)는 파일 전체를 보고 정한다.
LibreViewImport parseLibreViewCsv(String text) {
  final lines = text
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceFirst('\uFEFF', '')
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .map(_splitCsvLine)
      .toList();

  // 단위가 적힌 제목 줄을 찾는다
  final headerIndex = lines.indexWhere(
    (cols) =>
        cols.length >= 6 &&
        (cols[4].contains('mg/dL') || cols[4].contains('mmol/L')),
  );
  if (headerIndex < 0) throw const LibreViewFormatException();
  final mmol = lines[headerIndex][4].contains('mmol');

  final rows = <({String stamp, String value})>[];
  var skipped = 0;
  for (final cols in lines.skip(headerIndex + 1)) {
    if (cols.length < 6) {
      skipped++;
      continue;
    }
    final type = cols[3].trim();
    final value = type == '0'
        ? cols[4]
        : type == '1'
        ? cols[5]
        : null;
    if (value == null || value.trim().isEmpty) {
      // 인슐린·음식·메모 줄은 세지 않는다
      if (type != '0' && type != '1') continue;
      skipped++;
      continue;
    }
    rows.add((stamp: cols[2].trim(), value: value.trim()));
  }

  final dayFirst = _guessDayFirst(rows.map((r) => r.stamp));
  final byMinute = <DateTime, CgmReading>{};
  for (final row in rows) {
    final at = _parseStamp(row.stamp, dayFirst: dayFirst);
    final raw = double.tryParse(row.value.replaceAll(',', '.'));
    if (at == null || raw == null) {
      skipped++;
      continue;
    }
    final mgdl = (mmol ? raw * kMgdlPerMmol : raw).round();
    if (mgdl < 20 || mgdl > 600) {
      skipped++;
      continue;
    }
    byMinute.putIfAbsent(
      at,
      () =>
          CgmReading(recordedAt: at, valueMgdl: mgdl, source: 'libreview_csv'),
    );
  }
  final readings = byMinute.values.toList()
    ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  return LibreViewImport(readings, skipped);
}

List<String> _splitCsvLine(String line) {
  final out = <String>[];
  final buf = StringBuffer();
  var quoted = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        buf.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == ',') {
      out.add(buf.toString());
      buf.clear();
    } else {
      buf.write(ch);
    }
  }
  out.add(buf.toString());
  return out;
}

final _numericDate = RegExp(r'^(\d{1,4})[-./](\d{1,2})[-./](\d{1,4})');

/// 앞 두 숫자 중 12를 넘는 쪽이 일이다. 끝까지 모르면 오전/오후 표기가 있으면 월-일(미국식)로 본다.
bool _guessDayFirst(Iterable<String> stamps) {
  var hasMeridiem = false;
  for (final s in stamps) {
    final m = _numericDate.firstMatch(s);
    if (m == null || m.group(1)!.length == 4) continue;
    final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!);
    if (a > 12) return true;
    if (b > 12) return false;
    if (RegExp(r'AM|PM|오전|오후|午前|午後', caseSensitive: false).hasMatch(s)) {
      hasMeridiem = true;
    }
  }
  return !hasMeridiem;
}

final _time = RegExp(r'(\d{1,2}):(\d{2})(?::\d{2})?');

/// "12-21-2026 03:25 PM", "21-12-2026 15:25", "2026-12-21 오후 3:25", "2026/12/21 15:25" 등.
DateTime? _parseStamp(String s, {required bool dayFirst}) {
  final d = _numericDate.firstMatch(s);
  final t = _time.firstMatch(s.substring(d?.end ?? 0));
  if (d == null || t == null) return null;
  final p1 = int.parse(d.group(1)!), p2 = int.parse(d.group(2)!);
  final p3 = int.parse(d.group(3)!);
  late int year, month, day;
  if (d.group(1)!.length == 4) {
    (year, month, day) = (p1, p2, p3);
  } else {
    year = p3 < 100 ? 2000 + p3 : p3;
    (month, day) = dayFirst ? (p2, p1) : (p1, p2);
  }
  var hour = int.parse(t.group(1)!);
  final minute = int.parse(t.group(2)!);
  final upper = s.toUpperCase();
  final pm = upper.contains('PM') || s.contains('오후') || s.contains('午後');
  final am = upper.contains('AM') || s.contains('오전') || s.contains('午前');
  if (pm && hour < 12) hour += 12;
  if (am && hour == 12) hour = 0;
  if (month < 1 || month > 12 || day < 1 || day > 31 || hour > 23) return null;
  final at = DateTime(year, month, day, hour, minute);
  // 2월 30일 같은 값은 넘어간 날짜가 되니 버린다
  if (at.month != month || at.day != day) return null;
  return at;
}

/// 기간 요약(평균·최저·최고) 계산에 쓰려고 연속 혈당을 측정 기록 모양으로 바꾼다.
/// 화면에 기록으로 보이지 않고, 저장되지도 않는다.
List<Record> cgmAsRecords(Iterable<CgmReading> readings, String petId) => [
  for (final r in readings)
    Record(
      id: 'cgm-${r.recordedAt.millisecondsSinceEpoch}',
      petId: petId,
      writerId: '',
      recordedAt: r.recordedAt,
      glucoseValue: r.valueMgdl,
      measurementDevice: 'FreeStyle Libre',
      createdAt: r.recordedAt,
    ),
];
