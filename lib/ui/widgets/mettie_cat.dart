import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 스플래시 → 로그인으로 넘어갈 때 고양이가 날아가 자리를 잡게 하는 Hero 태그.
const String kMettieCatHeroTag = 'mettie-cat';

/// Hero 비행 중에는 움직임 없는 그림만 보인다 (비행 중에 점프를 다시 시작하지 않게).
Widget mettieCatFlight(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  return Image.asset(MettieCat.asset, fit: BoxFit.fill);
}

/// 스플래시·로그인에서 움직이는 메티 고양이.
///
/// - 처음 나타날 때 한 번 폴짝 뛴다 (웅크림 → 점프 → 착지 → 제자리).
/// - 가만히 있을 때는 숨 쉬듯 아주 조금 커졌다 작아지고, 가끔 눈을 깜빡인다.
/// - 누르면 다시 뛴다.
/// - 기기에서 '동작 줄이기'를 켠 사람에게는 움직이지 않는 그림만 보여 준다.
///
/// 그림은 assets/icons/mettie_cat.png (769×628): mettie_logo.png(705×564) 둘레에
/// 투명 여백 32px을 둔 것이다. 고양이 볼·귀·꼬리가 그림 테두리에 딱 붙어 있으면
/// 아이폰에서 그릴 때 맨 끝이 조금 깎여 잘린 것처럼 보이기 때문이다.
/// [width]는 여백을 뺀 고양이 자체의 너비이고, 위젯은 둘레 여백만큼 더 크다
/// ([padFor]).
class MettieCat extends StatefulWidget {
  final double width;

  /// 처음 그려질 때 뛰기 전에 기다리는 시간. null이면 뛰지 않는다.
  final Duration? hopDelay;

  /// 숨쉬기·눈 깜빡임
  final bool idle;

  /// 가만히 있을 때도 발밑 그림자를 보일지. false면 뛸 때만 보인다.
  final bool restShadow;

  /// 누르면 다시 뛴다
  final bool hopOnTap;

  /// 첫 점프가 끝났을 때 (움직임을 끈 기기에서는 바로) 불린다.
  final VoidCallback? onIntroDone;

  const MettieCat({
    super.key,
    required this.width,
    this.hopDelay,
    this.idle = true,
    this.restShadow = true,
    this.hopOnTap = false,
    this.onIntroDone,
  });

  static const String asset = 'assets/icons/mettie_cat.png';
  static const double aspect = 564 / 705;

  /// 그림 안에서 고양이 둘레의 투명 여백 (원본 705px 기준 32px)
  static const double _padRatio = 32 / 705;

  /// 너비 [width]인 고양이를 그릴 때 위젯 둘레에 붙는 여백 (논리 픽셀)
  static double padFor(double width) => width * _padRatio;

  @override
  State<MettieCat> createState() => _MettieCatState();
}

class _MettieCatState extends State<MettieCat> with TickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 820),
  );
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  Timer? _delay;
  Timer? _blinkTimer;
  final _random = math.Random();
  bool _started = false;
  bool _introDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _finishIntro();
      return;
    }
    if (widget.idle) {
      _breath.repeat();
      _scheduleBlink();
    }
    final delay = widget.hopDelay;
    if (delay == null) {
      _finishIntro();
    } else {
      _delay = Timer(delay, () {
        if (mounted) _hop.forward(from: 0).whenComplete(_finishIntro);
      });
    }
  }

  void _finishIntro() {
    if (_introDone) return;
    _introDone = true;
    // build 도중에 불리지 않게 다음 프레임으로 미룬다
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onIntroDone?.call();
    });
  }

  void _scheduleBlink() {
    _blinkTimer = Timer(
      Duration(milliseconds: 2400 + _random.nextInt(2600)),
      () async {
        if (!mounted) return;
        await _blink.forward(from: 0);
        if (!mounted) return;
        await _blink.reverse();
        // 가끔은 두 번 깜빡인다
        if (mounted && _random.nextDouble() < 0.25) {
          await _blink.forward(from: 0);
          if (mounted) await _blink.reverse();
        }
        if (mounted) _scheduleBlink();
      },
    );
  }

  @override
  void dispose() {
    _delay?.cancel();
    _blinkTimer?.cancel();
    _hop.dispose();
    _breath.dispose();
    _blink.dispose();
    super.dispose();
  }

  void _tap() {
    if (!widget.hopOnTap || _hop.isAnimating) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    _hop.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final h = w * MettieCat.aspect;
    final pad = MettieCat.padFor(w);
    final boxW = w + pad * 2;
    final boxH = h + pad * 2;
    final shadowH = w * 0.07;
    return GestureDetector(
      onTap: widget.hopOnTap ? _tap : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([_hop, _breath, _blink]),
        builder: (context, _) {
          final pose = _HopPose.at(_hop.value);
          // 숨쉬기: 세로로 1.5%만 커졌다 작아진다
          final breath = _breath.isAnimating
              ? 1 + 0.015 * (0.5 - 0.5 * math.cos(_breath.value * 2 * math.pi))
              : 1.0;
          final lift = pose.lift * w; // 위로 뜬 높이 (px)
          final airborne = (pose.lift / _HopPose.maxLift).clamp(0.0, 1.0);
          final shadowOpacity = widget.restShadow
              ? 0.10 * (1 - 0.6 * airborne)
              : 0.10 * airborne;
          return SizedBox(
            // 고양이 둘레에 여백을 두고, 그림자는 발 아래에 그린다
            width: boxW,
            height: boxH,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  bottom: pad - shadowH * 0.55,
                  child: Opacity(
                    opacity: shadowOpacity,
                    child: Container(
                      width: w * 0.62 * (1 - 0.3 * airborne),
                      height: shadowH,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(100, 30),
                        ),
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, -lift),
                  child: Transform(
                    // 발끝을 기준으로 웅크리고 늘어난다
                    alignment: Alignment(0, 2 * (pad + h) / boxH - 1),
                    transform: Matrix4.diagonal3Values(
                      pose.scaleX,
                      pose.scaleY * breath,
                      1,
                    ),
                    child: SizedBox(
                      width: boxW,
                      height: boxH,
                      child: CustomPaint(
                        foregroundPainter: _EyelidPainter(_blink.value),
                        child: Image.asset(
                          MettieCat.asset,
                          width: boxW,
                          height: boxH,
                          fit: BoxFit.fill,
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 점프 한 번의 모양. t는 0~1.
class _HopPose {
  final double scaleX;
  final double scaleY;
  final double lift; // 그림 너비에 대한 비율

  const _HopPose(this.scaleX, this.scaleY, this.lift);

  static const double maxLift = 0.16;

  static _HopPose at(double t) {
    double lerp(double a, double b, double x) => a + (b - a) * x;
    if (t <= 0) return const _HopPose(1, 1, 0);
    if (t < 0.2) {
      // 웅크리기
      final x = Curves.easeOut.transform(t / 0.2);
      return _HopPose(lerp(1, 1.08, x), lerp(1, 0.86, x), 0);
    }
    if (t < 0.5) {
      // 뛰어오르기
      final x = Curves.easeOutCubic.transform((t - 0.2) / 0.3);
      return _HopPose(lerp(1.08, 0.95, x), lerp(0.86, 1.08, x), maxLift * x);
    }
    if (t < 0.74) {
      // 내려오기
      final x = Curves.easeInCubic.transform((t - 0.5) / 0.24);
      return _HopPose(
        lerp(0.95, 1.0, x),
        lerp(1.08, 1.02, x),
        maxLift * (1 - x),
      );
    }
    if (t < 0.86) {
      // 착지하며 살짝 눌리기
      final x = Curves.easeOut.transform((t - 0.74) / 0.12);
      return _HopPose(lerp(1.0, 1.05, x), lerp(1.02, 0.93, x), 0);
    }
    // 제자리
    final x = Curves.easeOutBack.transform(((t - 0.86) / 0.14).clamp(0.0, 1.0));
    return _HopPose(lerp(1.05, 1, x), lerp(0.93, 1, x), 0);
  }
}

/// 눈 위에 검은 눈꺼풀을 위에서부터 내려 깜빡임을 만든다.
class _EyelidPainter extends CustomPainter {
  final double closed; // 0 = 뜬 눈, 1 = 감은 눈

  _EyelidPainter(this.closed);

  // mettie_cat.png(769×628, 둘레 여백 32px 포함) 기준 눈 영역 (여유 2px 포함)
  static const _eyes = [
    Rect.fromLTRB(74, 131, 122, 181),
    Rect.fromLTRB(155, 135, 203, 184),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (closed <= 0) return;
    final sx = size.width / 769;
    final sy = size.height / 628;
    final paint = Paint()..color = Colors.black;
    for (final e in _eyes) {
      final r = Rect.fromLTRB(
        e.left * sx,
        e.top * sy,
        e.right * sx,
        e.bottom * sy,
      );
      final lid = Rect.fromLTRB(
        r.left,
        r.top,
        r.right,
        r.top + r.height * closed,
      );
      canvas.drawRect(lid, paint);
    }
  }

  @override
  bool shouldRepaint(_EyelidPainter old) => old.closed != closed;
}
