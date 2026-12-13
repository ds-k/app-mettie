import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'l10n/l10n.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

// ─── 진입점 ────────────────────────────────────────────────────────────────────
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
  await initializeDateFormatting();

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ?? '',
  );

  // 개발용: --dart-define=DEV_LOGIN=이메일:비밀번호 로 실행하면 로그인 화면을 건너뛴다 (디버그 빌드만)
  const devLogin = String.fromEnvironment('DEV_LOGIN');
  final auth = Supabase.instance.client.auth;
  if (kDebugMode && devLogin.contains(':') && auth.currentSession == null) {
    final i = devLogin.indexOf(':');
    await auth.signInWithPassword(
      email: devLogin.substring(0, i),
      password: devLogin.substring(i + 1),
    );
  }

  runApp(const ProviderScope(child: MettieApp()));
}

// ─── 루트 위젯 ─────────────────────────────────────────────────────────────────
class MettieApp extends ConsumerWidget {
  const MettieApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: kSupportedLocales,
      localeResolutionCallback: resolveAppLocale,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
