import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/care_schedule.dart';
import '../../../data/repositories/care_repository.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../widgets/care_tile.dart';

/// 건강 일정 추가·수정 시트. [existing]이 있으면 수정하고 삭제할 수 있다.
Future<void> showCareScheduleSheet(
  BuildContext context, {
  required String petId,
  CareSchedule? existing,
}) {
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CareScheduleSheet(petId: petId, existing: existing),
  );
}

/// 종류를 고르면 반복 기본값을 맞춰 준다 (예방접종 매년, 구충 매달).
const _defaultInterval = <CareKind, int?>{
  CareKind.vaccine: 365,
  CareKind.deworm: 30,
  CareKind.medication: 1,
  CareKind.checkup: null,
  CareKind.custom: null,
};

class CareScheduleSheet extends ConsumerStatefulWidget {
  final String petId;
  final CareSchedule? existing;

  const CareScheduleSheet({super.key, required this.petId, this.existing});

  @override
  ConsumerState<CareScheduleSheet> createState() => _CareScheduleSheetState();
}

class _CareScheduleSheetState extends ConsumerState<CareScheduleSheet> {
  late CareKind _kind = widget.existing?.kind ?? CareKind.vaccine;
  late int? _interval = widget.existing == null
      ? _defaultInterval[_kind]
      : widget.existing!.intervalDays;
  late DateTime _due = widget.existing?.nextDueOn ?? DateTime.now();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _due = picked);
  }

  Future<void> _save() async {
    final l = context.l10n;
    final title = _title.text.trim();
    if (title.isEmpty) {
      _snack(l.careErrTitle);
      return;
    }
    final notes = _notes.text.trim();
    final s = CareSchedule(
      id: widget.existing?.id ?? '',
      petId: widget.petId,
      kind: _kind,
      title: title,
      intervalDays: _interval,
      nextDueOn: _due,
      notes: notes.isEmpty ? null : notes,
    );
    setState(() => _saving = true);
    try {
      final repo = ref.read(careRepositoryProvider);
      if (widget.existing == null) {
        await repo.createSchedule(s);
      } else {
        await repo.updateSchedule(s);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _snack(errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    setState(() => _saving = true);
    try {
      await ref
          .read(careRepositoryProvider)
          .deleteSchedule(widget.existing!.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _snack(errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
                    widget.existing == null ? l.careAdd : l.careEdit,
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
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final k in CareKind.values)
                    _chip(
                      label: careKindLabel(l, k),
                      icon: careKindIcon(k),
                      selected: _kind == k,
                      onTap: () => setState(() {
                        _kind = k;
                        if (widget.existing == null) {
                          _interval = _defaultInterval[k];
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _title,
                textInputAction: TextInputAction.next,
                decoration: _decoration(
                  l.careFieldTitle,
                  hint: l.careFieldTitleHint,
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(kRadiusLg),
                child: InputDecorator(
                  decoration: _decoration(l.careFieldNextDue),
                  child: Text(
                    DateFormat.yMMMEd(l.localeName).format(_due),
                    style: const TextStyle(color: kInk),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l.careFieldRepeat,
                style: const TextStyle(color: kSlate, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final d in {...kCareIntervals, _interval})
                    _chip(
                      label: careIntervalLabel(l, d),
                      selected: _interval == d,
                      onTap: () => setState(() => _interval = d),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _notes,
                maxLines: 2,
                decoration: _decoration(l.careFieldNotes),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  if (widget.existing != null) ...[
                    TextButton(
                      onPressed: _saving ? null : _delete,
                      style: TextButton.styleFrom(foregroundColor: kBrandError),
                      child: Text(l.commonDelete),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: kBrandBlue,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(l.commonSave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) => ChoiceChip(
    avatar: icon == null
        ? null
        : Icon(icon, size: 15, color: selected ? kBrandBlueDeep : kSlate),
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
