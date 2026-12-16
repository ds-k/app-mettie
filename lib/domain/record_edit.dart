import '../data/models/record.dart';
import 'timeline.dart';

/// 혈당 입력으로 받는 범위 (mg/dL). 반려동물용 혈당계가 숫자로 보여 주는 범위에 맞췄다.
/// 이 밖의 값은 오타일 가능성이 커서 저장 전에 막는다.
const int kGlucoseInputMin = 20;
const int kGlucoseInputMax = 750;

bool isGlucoseInputValid(int value) =>
    value >= kGlucoseInputMin && value <= kGlucoseInputMax;

/// 관찰 칩 중 전용 칼럼에 저장하는 항목 (나머지는 symptom_tags에 코드로 저장한다)
const _columnObservations = {
  'drink_more',
  'urinate_more',
  'poor_appetite',
  'vomit',
};

/// 저장된 기록에서 관찰 칩 선택 상태를 되살린다 (수정 화면 첫 값).
Set<String> observationsOf(Record r) => {
  if (r.waterIntake == 'increased') 'drink_more',
  if (r.urination == 'polyuria') 'urinate_more',
  if (r.appetite == 'partial' && !kindsOf(r).contains(EntryKind.meal))
    'poor_appetite',
  if (r.vomitCount > 0) 'vomit',
  ...?r.symptomTags,
};

/// 수정 화면에서 바꾼 값으로 UPDATE에 보낼 칼럼만 만든다.
///
/// [kinds]에 든 항목의 칼럼만 바꾸고, 나머지 칼럼(작성자, 측정기, 사료 브랜드 등)은 건드리지 않는다.
/// 칩으로 표현할 수 없는 예전 값(물 섭취 '감소' 등)은 사용자가 바꾸지 않으면 그대로 둔다.
Map<String, Object?> recordEditPatch(
  Record original, {
  required DateTime recordedAt,
  required Set<EntryKind> kinds,
  int? glucose,
  String? glucoseType,
  double? insulinDose,
  String? injectionStatus,
  bool doseOverride = false,
  double? foodAmountG,
  String? appetite,
  double? weightKg,
  Set<String> observations = const {},
  String? notes,
}) {
  final patch = <String, Object?>{
    'recorded_at': recordedAt.toUtc().toIso8601String(),
  };

  if (kinds.contains(EntryKind.glucose)) {
    patch['glucose_value'] = glucose;
    patch['glucose_type'] = glucoseType;
  }
  if (kinds.contains(EntryKind.insulin)) {
    final skipped = injectionStatus == 'skipped';
    patch['injection_status'] = injectionStatus;
    patch['insulin_dose'] = skipped ? 0 : insulinDose;
    patch['dose_override'] = !skipped && doseOverride;
  }
  if (kinds.contains(EntryKind.meal)) {
    patch['food_amount_g'] = foodAmountG;
    patch['appetite'] = appetite;
  }
  if (kinds.contains(EntryKind.weight)) {
    patch['weight_kg'] = weightKg;
  }
  if (kinds.contains(EntryKind.observation)) {
    String? keep(String? old, String chipValue, bool selected) =>
        selected ? chipValue : (old == chipValue ? null : old);
    patch['water_intake'] = keep(
      original.waterIntake,
      'increased',
      observations.contains('drink_more'),
    );
    patch['urination'] = keep(
      original.urination,
      'polyuria',
      observations.contains('urinate_more'),
    );
    // 사료 기록과 함께 저장된 예전 기록은 식욕을 사료 칸에서 고친다
    if (!kinds.contains(EntryKind.meal)) {
      patch['appetite'] = keep(
        original.appetite,
        'partial',
        observations.contains('poor_appetite'),
      );
    }
    patch['vomit_count'] = observations.contains('vomit')
        ? (original.vomitCount > 0 ? original.vomitCount : 1)
        : 0;
    patch['symptom_tags'] = observations
        .difference(_columnObservations)
        .toList();
    final trimmed = notes?.trim() ?? '';
    patch['notes'] = trimmed.isEmpty ? null : trimmed;
  }
  return patch;
}
