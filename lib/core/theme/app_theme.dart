import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: kFontFamily,
    // Quiet Stage: 앱 바탕은 한 가지 표면색. 카드(canvas)가 그 위에 뜬다
    scaffoldBackgroundColor: kSurface,
    colorScheme: const ColorScheme.light(
      primary: kBrandBlue,
      onPrimary: kOnDark,
      secondary: kBrandBlueDeep,
      onSecondary: kOnDark,
      error: kBrandError,
      surface: kSurface,
      onSurface: kInk,
    ),
    // 앱 바 — 플랫, 테두리 없음, 투명 배경
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: kHeading2,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    // 카드 — Quiet Stage: 테두리 대신 표면 밝기 차이. Card 위젯은 shadow 링 대신
    // 아주 옅은 선 하나만 남긴다 (Material Card는 다중 그림자를 받지 않는다)
    cardTheme: CardThemeData(
      elevation: 0,
      color: kCanvas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadiusXl),
        side: const BorderSide(color: kHairlineSoft, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    // 버튼 — Quiet Stage: 모서리 6, 내용을 감싸는 크기, 화면당 primary 하나
    // 기본 ElevatedButton — 잉크색 (button-primary)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kInk,
        foregroundColor: kOnDark,
        elevation: 0,
        textStyle: kButtonMd,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    // FilledButton — 브랜드 블루 (button-accent, 강조색은 지금 행동할 곳 하나)
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kBrandBlue,
        foregroundColor: kOnDark,
        elevation: 0,
        textStyle: kButtonMd,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kCharcoal,
        side: const BorderSide(color: kHairline),
        textStyle: kButtonMd,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: kButtonMd,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusSm),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kInk,
      contentTextStyle: kBodyMd.copyWith(color: kOnDark),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadiusLg),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: kCanvas,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadiusXl),
      ),
      titleTextStyle: kHeading2,
      contentTextStyle: kBodyMd,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: kCanvas,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusXl)),
      ),
    ),
    // 입력 필드 — 8px 라디어스, hairline 테두리
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kCanvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadiusMd),
        borderSide: const BorderSide(color: kHairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadiusMd),
        borderSide: const BorderSide(color: kHairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadiusMd),
        borderSide: const BorderSide(color: kBrandBlue, width: 1.5),
      ),
      hintStyle: kBodyMd.copyWith(color: kStone),
      labelStyle: kBodyMd.copyWith(color: kSlate),
    ),
    // BottomNavigationBar — 높이 64px, hairline 상단 테두리
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: kCanvas,
      selectedItemColor: kBrandBlue,
      unselectedItemColor: kStone,
      selectedLabelStyle: TextStyle(
        fontFamily: kFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: kFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    dividerTheme: const DividerThemeData(
      color: kHairline,
      thickness: 1,
      space: 0,
    ),
    textTheme: const TextTheme(
      displayLarge: kDisplay,
      headlineLarge: kHeading1,
      headlineMedium: kHeading2,
      headlineSmall: kHeading3,
      bodyLarge: kBodyLg,
      bodyMedium: kBodyMd,
      labelLarge: kButtonMd,
      labelSmall: kCaption,
    ),
  );
}
