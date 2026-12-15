import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// 화면 공통 카드. title을 주면 제목 줄(오른쪽 trailing 포함)을 위에 붙인다.
class SectionCard extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? trailing;
  final EdgeInsetsGeometry? padding;
  final Color color;

  const SectionCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding,
    this.color = kCanvas,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ??
          (title != null
              ? const EdgeInsets.fromLTRB(14, 14, 14, 12)
              : const EdgeInsets.all(14)),
      // Quiet Stage: 테두리 대신 1px 링이 든 그림자로 띄운다
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(kRadiusXl),
        boxShadow: kShadowWindow,
      ),
      child: title == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: kInk,
                      ),
                    ),
                    const Spacer(),
                    if (trailing != null)
                      Text(
                        trailing!,
                        style: const TextStyle(color: kSlate, fontSize: 13),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                child,
              ],
            ),
    );
  }
}
