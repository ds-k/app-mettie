import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/post.dart';
import '../../../data/repositories/community_repository.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../view_models/community_view_model.dart';

/// 글·댓글을 쓰기 전에 이용 규칙 동의를 확인한다. 동의했으면 true.
/// 앱스토어 UGC 기준: 이용자가 규칙(불쾌한 콘텐츠 무관용)에 동의해야 게시할 수 있다.
Future<bool> ensureCommunityAgreed(BuildContext context, WidgetRef ref) async {
  if (await ref.read(communityAgreedProvider.future)) return true;
  if (!context.mounted) return false;
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _RulesSheet(),
  );
  if (agreed != true) return false;
  await ref.read(communityRepositoryProvider).agreeToRules();
  ref.invalidate(communityAgreedProvider);
  return true;
}

class _RulesSheet extends StatelessWidget {
  const _RulesSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      decoration: const BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.communityRulesTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.communityRulesBody,
                style: const TextStyle(color: kCharcoal, height: 1.6),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  final base =
                      dotenv.env['WEB_BASE_URL'] ?? 'https://mettieapp.com';
                  launchUrl(
                    Uri.parse('$base/terms'),
                    mode: LaunchMode.inAppWebView,
                  );
                },
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(l.communityRulesTerms),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: kBrandBlue,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                child: Text(l.communityRulesAgree),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 신고 사유를 고르는 시트. 고르지 않고 닫으면 null.
Future<ReportReason?> showReportSheet(BuildContext context) {
  final l = context.l10n;
  return showModalBottomSheet<ReportReason>(
    context: context,
    useRootNavigator: true,
    backgroundColor: kSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheet) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(
                l.communityReportTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
            ),
            for (final r in ReportReason.values)
              ListTile(
                title: Text(reportReasonLabel(l, r)),
                onTap: () => Navigator.pop(sheet, r),
              ),
          ],
        ),
      ),
    ),
  );
}
