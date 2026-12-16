import 'package:flutter_test/flutter_test.dart';
import 'package:mettie/data/models/record.dart';
import 'package:mettie/domain/record_edit.dart';
import 'package:mettie/domain/timeline.dart';

Record _rec({
  int? glucose,
  double? dose,
  String? status,
  String? water,
  String? appetite,
  double? food,
  int vomit = 0,
  List<String>? tags,
  String? notes,
}) => Record(
  id: 'r1',
  petId: 'p',
  writerId: 'u',
  recordedAt: DateTime(2026, 12, 16, 8),
  glucoseValue: glucose,
  glucoseType: glucose == null ? null : 'pre_meal',
  insulinDose: dose,
  injectionStatus: status,
  waterIntake: water,
  appetite: appetite,
  foodAmountG: food,
  foodType: food == null ? null : 'dry',
  vomitCount: vomit,
  symptomTags: tags,
  notes: notes,
  createdAt: DateTime(2026, 12, 16, 8),
);

void main() {
  test('혈당 입력 범위', () {
    expect(isGlucoseInputValid(19), isFalse);
    expect(isGlucoseInputValid(20), isTrue);
    expect(isGlucoseInputValid(750), isTrue);
    expect(isGlucoseInputValid(751), isFalse);
  });

  test('혈당만 고치면 혈당 칼럼과 시각만 보낸다', () {
    final at = DateTime(2026, 12, 16, 9);
    final patch = recordEditPatch(
      _rec(glucose: 180),
      recordedAt: at,
      kinds: {EntryKind.glucose},
      glucose: 210,
      glucoseType: 'nadir',
    );
    expect(patch, {
      'recorded_at': at.toUtc().toIso8601String(),
      'glucose_value': 210,
      'glucose_type': 'nadir',
    });
  });

  test('건너뜀으로 고치면 용량 0, 중복 확인 표시는 끈다', () {
    final patch = recordEditPatch(
      _rec(dose: 2, status: 'given'),
      recordedAt: DateTime(2026, 12, 16, 8),
      kinds: {EntryKind.insulin},
      insulinDose: 2,
      injectionStatus: 'skipped',
      doseOverride: true,
    );
    expect(patch['insulin_dose'], 0);
    expect(patch['injection_status'], 'skipped');
    expect(patch['dose_override'], false);
  });

  test('관찰: 칩을 끄면 그 칼럼을 비우고, 칩으로 못 고르는 예전 값은 남긴다', () {
    final original = _rec(
      water: 'decreased',
      vomit: 2,
      tags: ['lethargy'],
      notes: '기운 없음',
    );
    expect(observationsOf(original), {'vomit', 'lethargy'});

    final patch = recordEditPatch(
      original,
      recordedAt: original.recordedAt,
      kinds: {EntryKind.observation},
      observations: {'vomit', 'drink_more'},
      notes: '  ',
    );
    expect(patch['water_intake'], 'increased');
    expect(patch['vomit_count'], 2); // 구토 횟수는 그대로
    expect(patch['symptom_tags'], isEmpty); // lethargy를 껐다
    expect(patch['notes'], isNull);

    final untouched = recordEditPatch(
      original,
      recordedAt: original.recordedAt,
      kinds: {EntryKind.observation},
      observations: {'vomit', 'lethargy'},
      notes: '기운 없음',
    );
    expect(untouched['water_intake'], 'decreased');
  });

  test('사료와 관찰이 함께 저장된 예전 기록은 식욕을 사료 칸에서 고친다', () {
    final original = _rec(food: 30, appetite: 'partial', notes: '메모');
    expect(observationsOf(original).contains('poor_appetite'), isFalse);
    final patch = recordEditPatch(
      original,
      recordedAt: original.recordedAt,
      kinds: {EntryKind.meal, EntryKind.observation},
      foodAmountG: 40,
      appetite: 'good',
      notes: '메모',
    );
    expect(patch['food_amount_g'], 40);
    expect(patch['appetite'], 'good');
  });
}
