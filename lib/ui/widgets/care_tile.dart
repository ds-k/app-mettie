import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/care_schedule.dart';
import '../../data/repositories/care_repository.dart';
import '../../domain/care.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../views/health/care_schedule_sheet.dart';
import 'status_pill.dart';

IconData careKindIcon(CareKind k) => switch (k) {
  CareKind.vaccine => LucideIcons.shieldPlus,
  CareKind.deworm => LucideIcons.bugOff,
  CareKind.medication => LucideIcons.pill,
  CareKind.checkup => LucideIcons.stethoscope,
  CareKind.custom => LucideIcons.calendarCheck,
};

Color careKindColor(CareKind k) => switch (k) {
  CareKind.vaccine => kTypeVaccine,
  CareKind.deworm => kTypeDeworm,
  CareKind.medication => kTypeMedication,
  CareKind.checkup => kTypeVisit,
  CareKind.custom => kTypeObservation,
};

/// 건강 일정 한 줄: 종류 아이콘, 이름, 반복, 기한 배지, 완료 버튼. 누르면 수정 시트를 연다.
class CareTile extends ConsumerWidget {
  final CareSchedule schedule;
  final DateTime now;

  const CareTile({super.key, required this.schedule, required this.now});

  Future<void> _complete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(careRepositoryProvider).complete(schedule.id, now);
      messenger.showSnackBar(
        SnackBar(content: Text(l.careDoneSnack(schedule.title))),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = schedule;
    final due = careDue(s.nextDueOn, now);
    final days = daysUntil(s.nextDueOn, now);
    final color = careKindColor(s.kind);

    final badge = switch (due) {
      CareDue.overdue => StatusPill(
        label: l.careDueOverdue(-days),
        foreground: kStatusError,
        background: kStatusErrorSoft,
      ),
      CareDue.today => StatusPill(
        label: l.careDueToday,
        foreground: kStatusError,
        background: kStatusErrorSoft,
      ),
      CareDue.soon => StatusPill(
        label: l.careDueInDays(days),
        foreground: kStatusWarn,
        background: kStatusWarnSoft,
      ),
      CareDue.later => StatusPill(
        label: DateFormat.Md(l.localeName).format(s.nextDueOn),
      ),
    };

    return InkWell(
      onTap: () => showCareScheduleSheet(context, petId: s.petId, existing: s),
      borderRadius: BorderRadius.circular(kRadiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(kRadiusMd),
              ),
              child: Icon(careKindIcon(s.kind), color: kOnDark, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: kInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${careKindLabel(l, s.kind)} · ${careIntervalLabel(l, s.intervalDays)}',
                    style: const TextStyle(color: kSlate, fontSize: 12),
                  ),
                ],
              ),
            ),
            badge,
            if (due != CareDue.later)
              TextButton(
                onPressed: () => _complete(context, ref),
                style: TextButton.styleFrom(
                  foregroundColor: kBrandBlueDeep,
                  minimumSize: const Size(48, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(l.careDone),
              ),
          ],
        ),
      ),
    );
  }
}
