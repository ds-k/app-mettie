import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'widgets/record_entry_bottom_sheet.dart';
import '../../../core/constants/app_colors.dart';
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

    showRecordEntrySheet(context);
  }

  @override
  Widget build(BuildContext context) {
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
          body: widget.navigationShell,
          // 하단에 붙인 탭 바. 아이콘만으로 뜻이 모호한 탭(건강·커뮤니티)이 있어 이름을 같이 보여 준다
          bottomNavigationBar: isKeyboardOpen
              ? null
              : DecoratedBox(
                  decoration: const BoxDecoration(
                    color: kCanvas,
                    border: Border(top: BorderSide(color: kHairline)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: 60,
                      child: Row(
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
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = widget.navigationShell.currentIndex == index;
    final color = isSelected ? kBrandBlueDeep : kStone;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: InkResponse(
          onTap: () => _onTabTapped(index),
          radius: 32,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 23),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return Expanded(
      child: Center(
        child: Semantics(
          label: context.l10n.navAddRecord,
          button: true,
          child: GestureDetector(
            onTap: _showRecordEntryBottomSheet,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: kBrandBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kBrandBlue.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(LucideIcons.plus, color: kOnDark, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
