import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../view_models/splash_view_model.dart';
import '../../widgets/mettie_cat.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> {
  // 준비가 오래 걸릴 때만 로딩 표시를 보여 준다 (대부분은 그 전에 넘어간다).
  Timer? _slowTimer;
  bool _slow = false;

  // 고양이 점프가 끝나고, 준비도 끝났을 때 다음 화면으로 간다.
  bool _introDone = false;
  String? _next;

  void _goIfReady() {
    final next = _next;
    if (_introDone && next != null && mounted) context.go(next);
  }

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _slow = true);
    });

    // 초기화 트리거
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(splashViewModelProvider.notifier).initializeApp();
      }
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 완료 시 라우팅
    ref.listen<SplashState>(splashViewModelProvider, (previous, next) {
      if (next.status == SplashStatus.complete) {
        _next = next.isAuth ? '/home' : '/login';
        _goIfReady();
      }
    });

    final splash = ref.watch(splashViewModelProvider);
    if (splash.status == SplashStatus.updateRequired) {
      return _UpdateRequired(storeUrl: splash.storeUrl);
    }

    // 기본(네이티브) 스플래시와 똑같은 자리에서 시작한다: logo_splash.png(1152)는
    // 288pt로 그려지고 그 안의 고양이는 641px → 약 160pt 너비로 한가운데에 있다.
    // 그래서 넘어가는 순간 고양이가 움직이지 않고, 그 자리에서 한 번 폴짝 뛴다.
    // 배경색·그림을 바꾸면 pubspec의 flutter_native_splash 설정도 함께 바꿔야 한다.
    return Scaffold(
      backgroundColor: kHeroSkyFrom,
      body: Stack(
        children: [
          Center(
            child: Hero(
              tag: kMettieCatHeroTag,
              flightShuttleBuilder: mettieCatFlight,
              child: MettieCat(
                width: 641 / 4,
                hopDelay: const Duration(milliseconds: 120),
                idle: false,
                restShadow: false,
                onIntroDone: () {
                  _introDone = true;
                  _goIfReady();
                },
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.55),
            child: AnimatedOpacity(
              opacity: _slow ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(kBrandBlue),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 최소 지원 버전보다 낮을 때 앱 사용을 막는 화면.
class _UpdateRequired extends StatelessWidget {
  final String? storeUrl;
  const _UpdateRequired({required this.storeUrl});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: kHeroSkyFrom,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/icons/mettie_logo.png', width: 96),
              const SizedBox(height: 28),
              Text(
                l.updateTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.updateBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: kSlate,
                  height: 1.5,
                ),
              ),
              if (storeUrl?.isNotEmpty ?? false) ...[
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => launchUrl(
                    Uri.parse(storeUrl!),
                    mode: LaunchMode.externalApplication,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: kBrandBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l.updateButton),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
