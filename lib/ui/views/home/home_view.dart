import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'widgets/add_entry_sheet.dart';
import '../../../data/care_reminders.dart';
import '../../../data/repositories/care_repository.dart';
import '../../view_models/care_view_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../view_models/dashboard_view_model.dart';
import '../../view_models/pet_management_view_model.dart';

class HomeView extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const HomeView({super.key, required this.navigationShell});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  void _onTabTapped(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _showRecordEntryBottomSheet() {
    final petsAsync = ref.read(petsProvider);
    if (petsAsync.value?.isEmpty ?? true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.needPetFirstForRecord)),
      );
      _onTabTapped(1);
      return;
    }

    final pet = ref.read(currentPetProvider);
    if (pet != null) showAddEntrySheet(context, pet);
  }

  /// 건강 일정이 바뀌면 모든 펫의 예정일 알림을 다시 예약한다.
  Future<void> _syncReminders() async {
    final l = context.l10n;
    try {
      final items = await ref
          .read(careRepositoryProvider)
          .fetchActiveWithPetNames();
      await ref.read(careRemindersProvider).sync(items, l);
    } catch (e) {
      debugPrint('건강 일정 알림 예약 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(careSchedulesProvider, (_, next) {
      if (next.hasValue) _syncReminders();
    });
    final petsAsync = ref.watch(petsProvider);

    // 에러 발생 시 (기존 데이터가 있으면 그대로 보여준다)
    if (petsAsync.hasError && !petsAsync.hasValue) {
      return Scaffold(
        backgroundColor: kSurface,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  LucideIcons.alertCircle,
                  color: kBrandError,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.commonLoadError,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage(context.l10n, petsAsync.error),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: kSlate),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => ref.refresh(petsProvider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBrandBlue,
                    foregroundColor: kOnDark,
                  ),
                  child: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 최초 로딩 중 — 다시 불러오는 중에 스피너로 바꾸면 탭 셸 전체가 다시 만들어진다
    if (!petsAsync.hasValue) {
      return const Scaffold(
        backgroundColor: kSurface,
        body: Center(child: CircularProgressIndicator(color: kBrandBlue)),
      );
    }

    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark, // 상태표시줄 아이콘 검정색(어두운 색)으로 변경
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kHeroSkyFrom, kHeroSkyTo],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true, // 바텀 네비게이션이 콘텐츠 위에 플로팅되도록 true 설정
          body: widget.navigationShell,
          bottomNavigationBar: isKeyboardOpen
              ? null
              : SafeArea(
                  child: Container(
                    margin: const EdgeInsets.only(left: 20, right: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.65),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildNavItem(
                                0,
                                LucideIcons.house,
                                context.l10n.navHome,
                              ),
                              _buildNavItem(
                                1,
                                LucideIcons.heartPulse,
                                context.l10n.navHealth,
                              ),
                              _buildAddButton(),
                              _buildNavItem(
                                2,
                                LucideIcons.sparkle,
                                context.l10n.navCoach,
                              ),
                              _buildNavItem(
                                3,
                                LucideIcons.messagesSquare,
                                context.l10n.navCommunity,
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

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = widget.navigationShell.currentIndex == index;
    return Semantics(
      label: label,
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () => _onTabTapped(index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? kSlate.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Icon(icon, color: isSelected ? kInk : kSlate, size: 26),
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return Semantics(
      label: context.l10n.navAddRecord,
      button: true,
      child: GestureDetector(
        onTap: _showRecordEntryBottomSheet,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: kBrandBlue,
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              BoxShadow(
                color: kBrandBlue.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(LucideIcons.plus, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}
