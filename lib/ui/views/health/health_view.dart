import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/pet_app_bar.dart';
import '../book/book_view.dart';
import '../trends/trends_view.dart';

/// 건강 탭에서 고를 수 있는 화면. 주소의 `?tab=` 값과 같다.
enum HealthSegment {
  summary,
  trends;

  static HealthSegment parse(String? value) => HealthSegment.values.firstWhere(
    (s) => s.name == value,
    orElse: () => HealthSegment.summary,
  );
}

/// 건강 탭: 요약(프로필·질환 모듈·가족)과 추이를 위쪽 세그먼트로 오간다.
class HealthView extends StatefulWidget {
  final HealthSegment initialSegment;

  const HealthView({super.key, this.initialSegment = HealthSegment.summary});

  @override
  State<HealthView> createState() => _HealthViewState();
}

class _HealthViewState extends State<HealthView> {
  late HealthSegment _segment = widget.initialSegment;

  @override
  void didUpdateWidget(HealthView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 다른 탭에서 /home/health?tab=trends로 들어오면 그 세그먼트로 바꾼다
    if (oldWidget.initialSegment != widget.initialSegment) {
      _segment = widget.initialSegment;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: PetAppBar(subtitle: l.navHealth),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<HealthSegment>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: HealthSegment.summary,
                    label: Text(l.healthSegSummary),
                  ),
                  ButtonSegment(
                    value: HealthSegment.trends,
                    label: Text(l.navTrends),
                  ),
                ],
                selected: {_segment},
                onSelectionChanged: (s) => setState(() => _segment = s.first),
                // 추이 안의 기간 선택(진한 버튼)과 구분되게, 탭처럼 옅게
                style: SegmentedButton.styleFrom(
                  backgroundColor: kSurfaceSoft,
                  foregroundColor: kSlate,
                  selectedBackgroundColor: kCanvas,
                  selectedForegroundColor: kInk,
                  side: const BorderSide(color: kHairline),
                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _segment.index,
              children: const [HealthSummaryPane(), TrendsPane()],
            ),
          ),
        ],
      ),
    );
  }
}
