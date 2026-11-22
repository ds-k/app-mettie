import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/pet_app_bar.dart';

/// 커뮤니티 탭. 게시판이 들어오기 전까지 안내만 보여 준다.
class CommunityView extends StatelessWidget {
  const CommunityView({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: PetAppBar(title: l.navCommunity),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.messagesSquare, color: kStone, size: 40),
              const SizedBox(height: 12),
              Text(
                l.communityComingSoon,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kSlate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
