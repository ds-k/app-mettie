import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/care_schedule.dart';
import '../../../data/repositories/care_repository.dart';
import '../../../domain/care.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../view_models/care_view_model.dart';

/// 접종·구충·투약·진료를 했다고 남기는 시트.
/// 같은 종류의 일정이 있으면 그 일정을 완료 처리하고(다음 예정일이 밀린다), 없으면 이력만 남긴다.
Future<void> showCareLogSheet(
  BuildContext context, {
  required String petId,
  required CareKind kind,
}) {
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CareLogSheet(petId: petId, kind: kind),
  );
}

class CareLogSheet extends ConsumerStatefulWidget {
  final String petId;
  final CareKind kind;

  const CareLogSheet({super.key, required this.petId, required this.kind});

  @override
  ConsumerState<CareLogSheet> createState() => _CareLogSheetState();
}

class _CareLogSheetState extends ConsumerState<CareLogSheet> {
  /// 고른 일정. null이면 직접 입력.
  CareSchedule? _schedule;
  bool _pickedOnce = false;
  DateTime _doneOn = DateTime.now();
  final _title = TextEditingController();
  final _notes = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _doneOn,
      firstDate: now.subtract(const Duration(days: 365 * 3)),
      lastDate: now,
    );
    if (picked != null) setState(() => _doneOn = picked);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final title = _title.text.trim();
    if (_schedule == null && title.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l.careErrTitle)));
      return;
    }
    final notes = _notes.text.trim().isEmpty ? null : _notes.text.trim();
    setState(() => _saving = true);
    try {
      final repo = ref.read(careRepositoryProvider);
      if (_schedule != null) {
        await repo.complete(_schedule!.id, _doneOn, notes: notes);
      } else {
        await repo.addLog(
          petId: widget.petId,
          kind: widget.kind,
          title: title,
          doneOn: _doneOn,
          notes: notes,
        );
      }
      messenger.showSnackBar(SnackBar(content: Text(l.careLogSaved)));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final schedules = (ref.watch(careSchedulesProvider).value ?? const [])
        .where((s) => s.kind == widget.kind)
        .toList();
    // 처음 열 때 가장 임박한 같은 종류 일정을 골라 둔다
    if (!_pickedOnce && ref.read(careSchedulesProvider).hasValue) {
      _pickedOnce = true;
      _schedule = schedules.firstOrNull;
    }
    final next = _schedule == null ? null : nextDueAfter(_schedule!, _doneOn);

    return Container(
      decoration: const BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l.careLogSheetTitle(careKindLabel(l, widget.kind)),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kInk,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: l.commonClose,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, color: kSlate),
                  ),
                ],
              ),
              if (schedules.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  l.careLogPickSchedule,
                  style: const TextStyle(color: kSlate, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in schedules)
                      _chip(
                        s.title,
                        _schedule?.id == s.id,
                        () => setState(() => _schedule = s),
                      ),
                    _chip(
                      l.careLogOther,
                      _schedule == null,
                      () => setState(() => _schedule = null),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ] else
                const SizedBox(height: 8),
              if (_schedule == null) ...[
                TextField(
                  controller: _title,
                  autofocus: schedules.isEmpty,
                  decoration: _decoration(
                    l.careFieldTitle,
                    hint: l.careFieldTitleHint,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(kRadiusLg),
                child: InputDecorator(
                  decoration: _decoration(l.careFieldDoneOn),
                  child: Text(
                    DateFormat.yMMMEd(l.localeName).format(_doneOn),
                    style: const TextStyle(color: kInk),
                  ),
                ),
              ),
              if (next != null) ...[
                const SizedBox(height: 6),
                Text(
                  l.careLogNextDue(DateFormat.yMMMd(l.localeName).format(next)),
                  style: const TextStyle(color: kBrandBlueDeep, fontSize: 12),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _notes,
                maxLines: 2,
                decoration: _decoration(l.careFieldNotes),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: kBrandBlue,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: Text(l.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    selectedColor: kBrandBlueSoft,
    backgroundColor: kCanvas,
    side: BorderSide(color: selected ? kBrandBlue : kHairline),
    labelStyle: TextStyle(
      color: selected ? kBrandBlueDeep : kCharcoal,
      fontSize: 13,
    ),
    shape: const StadiumBorder(),
    onSelected: (_) => onTap(),
  );

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: kCanvas,
    isDense: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(kRadiusLg),
      borderSide: const BorderSide(color: kHairline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(kRadiusLg),
      borderSide: const BorderSide(color: kHairline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(kRadiusLg),
      borderSide: const BorderSide(color: kBrandBlue, width: 1.5),
    ),
  );
}
