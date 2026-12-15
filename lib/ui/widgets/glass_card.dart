import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// 예전 유리 카드 자리. Quiet Stage에서는 반투명끼리 겹치지 않게 불투명한
/// 표면에 1px 링 그림자로 띄운다. 이름과 인자는 그대로 둬 호출부를 바꾸지 않는다.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color backgroundColor;

  /// 쓰지 않는다. 예전 호출부 호환용.
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = kRadiusXl,
    this.backgroundColor = kCanvas,
    this.blurSigma = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: kShadowWindow,
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
