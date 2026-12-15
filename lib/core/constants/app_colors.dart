import 'package:flutter/material.dart';

// ─── Brand & Accent ───────────────────────────────────────────────────────────
const Color kBrandBlue = Color(0xFF139CE1);
const Color kBrandBlueDeep = Color(0xFF0284C7);
const Color kBrandBlueSoft = Color(0xFFE0F2FE);
const Color kBrandWarn = Color(0xFFF59E0B);
const Color kBrandError = Color(0xFFE11D48);
const Color kWarmCoral = Color(0xFFF97316);

// ─── 상태 (값이 범위를 벗어났을 때만 쓴다) ──────────────────────────────────────
const Color kStatusOk = Color(0xFF059669);
const Color kStatusOkSoft = Color(0xFFD1FAE5);
const Color kStatusWarn = Color(0xFFD97706);
const Color kStatusWarnSoft = Color(0xFFFEF3C7);
const Color kStatusError = Color(0xFFE11D48);
const Color kStatusErrorSoft = Color(0xFFFFE4EA);
const Color kStatusSevere = Color(0xFFB91C1C);

// ─── 기록 종류 (타임라인 점, 그래프 표식) ───────────────────────────────────────
const Color kTypeInsulin = Color(0xFF139CE1);
const Color kTypeFood = Color(0xFFF97316);
const Color kTypeWeight = Color(0xFF8B5CF6);
const Color kTypeObservation = Color(0xFF94A3B8);
const Color kTypeVaccine = Color(0xFF0D9488);
const Color kTypeDeworm = Color(0xFF65A30D);
const Color kTypeMedication = Color(0xFFDB2777);
const Color kTypeVisit = Color(0xFF4F46E5);

// ─── Surface ──────────────────────────────────────────────────────────────────
const Color kCanvas = Color(0xFFFFFFFF);
const Color kCanvasDark = Color(0xFF0F172A);
const Color kSurface = Color(0xFFF8FAFC);
const Color kSurfaceSoft = Color(0xFFF1F5F9);
const Color kHairline = Color(0xFFE2E8F0);
const Color kHairlineSoft = Color(0xFFF1F5F9);

// ─── Hero Atmospheric Gradients ───────────────────────────────────────────────
const Color kHeroSkyFrom = Color(0xFFE0F2FE);
const Color kHeroSkyTo = Color(0xFFFAFAF9);
const Color kHeroDarkFrom = Color(0xFF0284C7);
const Color kHeroDarkTo = Color(0xFF139CE1);

// ─── Text ─────────────────────────────────────────────────────────────────────
const Color kInk = Color(0xFF020617);
const Color kCharcoal = Color(0xFF334155);
const Color kSlate = Color(0xFF64748B);
const Color kStone = Color(0xFF94A3B8);
const Color kOnDark = Color(0xFFFFFFFF);

// ─── Border Radius Scale ──────────────────────────────────────────────────────
// Quiet Stage: 버튼 6 · 입력창 8 · 토스트·팝오버 10 · 창(카드) 12 · 태그 pill
const double kRadiusXs = 4.0;
const double kRadiusSm = 6.0;
const double kRadiusMd = 8.0;
const double kRadiusLg = 10.0;
const double kRadiusXl = 12.0;
const double kRadiusFull = 9999.0;

// ─── Quiet Stage 그림자 ───────────────────────────────────────────────────────
// 모든 그림자에 1px 링이 있어 밝은 바탕에서도 윗변이 사라지지 않는다.
// 테두리 대신 이 그림자와 표면 밝기 차이로 카드를 띄운다.
const List<BoxShadow> kShadowWindow = [
  BoxShadow(color: Color(0x0F0F172A), spreadRadius: 1),
  BoxShadow(color: Color(0x0A0F172A), blurRadius: 2, offset: Offset(0, 1)),
];
const List<BoxShadow> kShadowFloat = [
  BoxShadow(color: Color(0x140F172A), spreadRadius: 1),
  BoxShadow(color: Color(0x1A0F172A), blurRadius: 24, offset: Offset(0, 8)),
];

// ─── Tabular figures FontFeature (혈당/수치 표기 시 적용) ──────────────────────
const List<FontFeature> kTabularFigures = [FontFeature.tabularFigures()];
