import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/care_schedule.dart';
import '../../../../data/models/pet.dart';
import '../../../../domain/timeline.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/labels.dart';
import '../../../widgets/care_tile.dart';
import '../../health/care_log_sheet.dart';
import 'record_entry_bottom_sheet.dart';

/// 가운데 + 버튼: 무엇을 기록할지 먼저 고르고, 고른 종류의 입력 시트를 연다.
/// 질환 모듈 기록(당뇨)은 그 질환이 켜진 펫에서만 보인다.
Future<void> showAddEntrySheet(BuildContext context, Pet pet) async {
  final choice = await showModalBottomSheet<Object>(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddEntrySheet(pet: pet),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case Set<EntryKind> kinds:
      await showRecordEntrySheet(context, initialKinds: kinds);
    case CareKind kind:
      await showCareLogSheet(context, petId: pet.id, kind: kind);
  }
}

class _AddEntrySheet extends StatelessWidget {
  final Pet pet;
  const _AddEntrySheet({required this.pet});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget record(String label, IconData icon, Color color, Set<EntryKind> k) =>
        _GridItem(
          label: label,
          icon: icon,
          color: color,
          onTap: () => Navigator.pop(context, k),
        );
    Widget care(CareKind k) => _GridItem(
      label: careKindLabel(l, k),
      icon: careKindIcon(k),
      color: careKindColor(k),
      onTap: () => Navigator.pop(context, k),
    );

    return Container(
      decoration: const BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kHairline,
                    borderRadius: BorderRadius.circular(kRadiusFull),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l.addSheetTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              if (pet.hasDiabetes)
                _Group(
                  title: l.addGroupDiabetes,
                  children: [
                    record(l.kindGlucose, LucideIcons.droplet, kTypeInsulin, {
                      EntryKind.glucose,
                    }),
                    record(l.kindInsulin, LucideIcons.syringe, kTypeInsulin, {
                      EntryKind.insulin,
                    }),
                    record(
                      l.kindGlucoseInsulin,
                      LucideIcons.zap,
                      kBrandBlueDeep,
                      {EntryKind.glucose, EntryKind.insulin},
                    ),
                  ],
                ),
              _Group(
                title: l.addGroupDaily,
                children: [
                  record(l.kindMeal, LucideIcons.utensils, kTypeFood, {
                    EntryKind.meal,
                  }),
                  record(l.kindWeight, LucideIcons.scale, kTypeWeight, {
                    EntryKind.weight,
                  }),
                  record(l.kindObservation, LucideIcons.eye, kSlate, {
                    EntryKind.observation,
                  }),
                ],
              ),
              _Group(
                title: l.addGroupCare,
                children: [
                  care(CareKind.vaccine),
                  care(CareKind.deworm),
                  care(CareKind.medication),
                  care(CareKind.checkup),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Group({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: kSlate,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          // 한 줄에 4칸. 3개짜리 묶음도 칸 크기를 맞춘다
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: i < children.length
                      ? children[i]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _GridItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GridItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: _buildTile(),
    );
  }

  Widget _buildTile() {
    return Material(
      color: kCanvas,
      borderRadius: BorderRadius.circular(kRadiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(kRadiusLg),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(kRadiusLg),
            border: Border.all(color: kHairline),
          ),
          child: Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(kRadiusMd),
                ),
                child: Icon(icon, color: kOnDark, size: 19),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: kInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
