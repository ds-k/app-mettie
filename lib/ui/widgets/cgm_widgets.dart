import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/cgm.dart';
import '../../data/models/pet.dart';
import '../../data/models/record.dart';
import '../../domain/glucose.dart';
import '../../l10n/l10n.dart';
import 'glucose_chart.dart';
import 'section_card.dart';
import 'status_pill.dart';

/// "방금", "12분 전", "3시간 전", 하루가 넘으면 날짜와 시각.
String cgmAgo(AppLocalizations l, DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.inMinutes < 1) return l.timeJustNow;
  if (d.inMinutes < 60) return l.timeMinutesAgo(d.inMinutes);
  if (d.inHours < 24) return l.timeHoursAgo(d.inHours);
  return DateFormat.Md(l.localeName).add_Hm().format(t);
}

IconData cgmTrendIcon(int trend) => switch (trend) {
  1 => LucideIcons.arrowDown,
  2 => LucideIcons.arrowDownRight,
  4 => LucideIcons.arrowUpRight,
  5 => LucideIcons.arrowUp,
  _ => LucideIcons.arrowRight,
};

String cgmTrendLabel(AppLocalizations l, int trend) => switch (trend) {
  1 => l.cgmTrend1,
  2 => l.cgmTrend2,
  4 => l.cgmTrend4,
  5 => l.cgmTrend5,
  _ => l.cgmTrend3,
};

/// 큰 숫자 + 단위 + 추세 화살표 + 상태. 범위는 모르면 상태를 빼고 그린다.
class CgmValueRow extends StatelessWidget {
  final CgmReading reading;
  final DateTime now;
  final GlucoseRange? range;
  const CgmValueRow({
    super.key,
    required this.reading,
    required this.now,
    this.range,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = range?.classify(reading.valueMgdl);
    final color = status == null || status == GlucoseStatus.inRange
        ? kInk
        : glucoseStatusColor(status);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '${reading.valueMgdl}',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            height: 1.1,
            color: color,
            fontFeatures: kTabularFigures,
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 5),
          child: Text('mg/dL', style: TextStyle(color: kSlate, fontSize: 12)),
        ),
        if (reading.trend != null) ...[
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Semantics(
              label: cgmTrendLabel(l, reading.trend!),
              child: Icon(cgmTrendIcon(reading.trend!), size: 22, color: color),
            ),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              cgmTrendLabel(l, reading.trend!),
              style: const TextStyle(
                color: kSlate,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text(
            cgmAgo(l, reading.recordedAt, now),
            style: const TextStyle(color: kSlate, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

/// 홈: 리브레 지금 혈당과 최근 12시간 곡선.
class CgmNowCard extends StatelessWidget {
  final Pet pet;
  final CgmReading latest;
  final List<CgmReading> readings;
  final List<Record> records;
  final DateTime now;
  final VoidCallback? onTap;

  const CgmNowCard({
    super.key,
    required this.pet,
    required this.latest,
    required this.readings,
    required this.records,
    required this.now,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final range = GlucoseRange.forPet(pet);
    final status = range.classify(latest.valueMgdl);
    const labelStyle = TextStyle(
      color: kSlate,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.activity, size: 14, color: kBrandBlue),
                const SizedBox(width: 4),
                Text(
                  l.cgmCardLabel(DateFormat('HH:mm').format(latest.recordedAt)),
                  style: labelStyle,
                ),
                const Spacer(),
                StatusPill.glucose(status, l),
              ],
            ),
            const SizedBox(height: 4),
            CgmValueRow(reading: latest, now: now, range: range),
            const SizedBox(height: 8),
            GlucoseChart(
              records: records,
              cgm: readings,
              range: range,
              from: now.subtract(const Duration(hours: 12)),
              to: now,
              compact: true,
              height: 64,
            ),
            const SizedBox(height: 2),
            Text(l.cgmLast12h, style: labelStyle),
          ],
        ),
      ),
    );
  }
}
