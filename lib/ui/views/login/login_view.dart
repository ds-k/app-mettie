import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../l10n/l10n.dart';

/// 첫 로그인 화면 (Quiet Stage).
///
/// 위: 로고와 한 줄 소개. 아래: Apple · Google · 이메일 순서의 버튼과
/// 약관 안내. 소셜 로그인은 따로 동의 화면이 없으므로, 버튼 바로 아래에서
/// 이용약관·개인정보처리방침을 열어 볼 수 있게 한다.
class LoginView extends ConsumerWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kHeroSkyFrom, kCanvas],
          stops: [0.0, 0.45],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 소개는 버튼 위 빈 공간의 가운데보다 조금 위에 둔다.
                        Expanded(
                          child: Align(
                            alignment: const Alignment(0, -0.2),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // ─── 소개 ───────────────────────────────────────────
                                Image.asset(
                                  'assets/icons/mettie_logo.png',
                                  height: 64,
                                ),
                                const SizedBox(height: 28),
                                Text(
                                  l.loginHeadline,
                                  textAlign: TextAlign.center,
                                  style: kDisplay.copyWith(
                                    fontSize: 24,
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l.loginSubtitle,
                                  textAlign: TextAlign.center,
                                  style: kSecondary.copyWith(
                                    fontSize: 14,
                                    height: 1.6,
                                  ),
                                ),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                        // ─── 로그인 버튼 ────────────────────────────────────
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _LoginButton(
                              label: l.loginWithApple,
                              background: kInk,
                              foreground: kOnDark,
                              icon: SvgPicture.asset(
                                'assets/icons/apple_logo.svg',
                                width: 18,
                                height: 18,
                                colorFilter: const ColorFilter.mode(
                                  kOnDark,
                                  BlendMode.srcIn,
                                ),
                              ),
                              onPressed: () => ref
                                  .read(authRepositoryProvider)
                                  .signInWithApple(),
                            ),
                            const SizedBox(height: 10),
                            _LoginButton(
                              label: l.loginWithGoogle,
                              background: kCanvas,
                              foreground: kInk,
                              border: kHairline,
                              icon: SvgPicture.asset(
                                'assets/icons/google_logo.svg',
                                width: 18,
                                height: 18,
                              ),
                              onPressed: () => ref
                                  .read(authRepositoryProvider)
                                  .signInWithGoogle(),
                            ),
                            const SizedBox(height: 10),
                            _LoginButton(
                              label: l.loginWithEmail,
                              background: kCanvas,
                              foreground: kInk,
                              border: kHairline,
                              icon: const Icon(
                                LucideIcons.mail,
                                size: 18,
                                color: kCharcoal,
                              ),
                              onPressed: () => context.push('/login/email'),
                            ),
                            const SizedBox(height: 20),
                            const _TermsNotice(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final Color background;
  final Color foreground;
  final Color? border;
  final VoidCallback onPressed;

  const _LoginButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          elevation: 0,
          shadowColor: Colors.transparent,
          side: border == null ? null : BorderSide(color: border!),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadiusMd),
          ),
          textStyle: kButtonMd.copyWith(fontSize: 15),
        ),
        // 아이콘은 왼쪽에 고정하고 글자는 가운데에 둔다 (세 버튼의 글자 위치가 같게).
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(alignment: Alignment.centerLeft, child: icon),
            Text(
              label,
              style: kButtonMd.copyWith(fontSize: 15, color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

/// "계속하면 이용약관 및 개인정보처리방침에 동의하게 됩니다." — 두 링크는 웹 페이지를 연다.
class _TermsNotice extends StatefulWidget {
  const _TermsNotice();

  @override
  State<_TermsNotice> createState() => _TermsNoticeState();
}

class _TermsNoticeState extends State<_TermsNotice> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => _open('terms');
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => _open('privacy');

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  Future<void> _open(String path) async {
    final base = dotenv.env['WEB_BASE_URL'] ?? 'https://mettieapp.com';
    final url = Uri.parse('$base/$path');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.inAppWebView);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // 번역마다 링크 위치가 달라서, 자리표시 글자로 문장을 세 조각으로 나눈다.
    final sentence = l.loginTermsNotice('\u0001', '\u0002');
    final first = sentence.split('\u0001');
    final second = first.last.split('\u0002');
    const base = TextStyle(
      fontFamily: kFontFamily,
      fontSize: 12,
      height: 1.5,
      color: kSlate,
    );
    final link = base.copyWith(
      color: kCharcoal,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: kStone,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: first.first),
          TextSpan(text: l.settingsTerms, style: link, recognizer: _terms),
          TextSpan(text: second.first),
          TextSpan(text: l.settingsPrivacy, style: link, recognizer: _privacy),
          TextSpan(text: second.last),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
