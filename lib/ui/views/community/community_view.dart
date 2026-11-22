import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/post.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../view_models/community_view_model.dart';
import '../../view_models/dashboard_view_model.dart';
import '../../widgets/pet_app_bar.dart';
import 'community_rules.dart';

/// 커뮤니티 탭: 카테고리·태그로 거르는 글 게시판.
class CommunityView extends ConsumerWidget {
  const CommunityView({super.key});

  Future<void> _write(BuildContext context, WidgetRef ref) async {
    if (await ensureCommunityAgreed(context, ref) && context.mounted) {
      context.push('/community/write');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final query = ref.watch(communityQueryProvider);
    final posts = ref.watch(postsProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final notifier = ref.read(communityQueryProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: PetAppBar(
        title: l.navCommunity,
        actions: [
          IconButton(
            tooltip: l.communityWrite,
            onPressed: () => _write(context, ref),
            icon: const Icon(LucideIcons.squarePen, color: kCharcoal, size: 22),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final c in <PostCategory?>[null, ...PostCategory.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(
                        c == null ? l.communityCatAll : postCategoryLabel(l, c),
                      ),
                      selected: query.category == c,
                      showCheckmark: false,
                      selectedColor: kInk,
                      backgroundColor: kCanvas,
                      side: const BorderSide(color: kHairline),
                      labelStyle: TextStyle(
                        color: query.category == c ? kOnDark : kCharcoal,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) => notifier.setCategory(c),
                    ),
                  ),
              ],
            ),
          ),
          if (query.tag != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: Text('#${query.tag}'),
                  onDeleted: () => notifier.setTag(null),
                  backgroundColor: kBrandBlueSoft,
                  side: BorderSide.none,
                  labelStyle: const TextStyle(color: kBrandBlueDeep),
                ),
              ),
            ),
          const SizedBox(height: 4),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(postsProvider.future),
              child: posts.when(
                skipLoadingOnRefresh: true,
                data: (list) => list.isEmpty
                    ? ListView(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(48),
                            child: Text(
                              l.communityEmpty,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: kSlate),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, color: kHairline),
                        itemBuilder: (_, i) =>
                            PostTile(post: list[i], now: now),
                      ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: kBrandBlue),
                ),
                error: (e, _) => ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(48),
                      child: Text(
                        l.commonLoadError,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kSlate),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 목록의 글 한 줄: 카테고리, 제목, 본문 앞부분, 태그, 작성자·시각·댓글·좋아요.
class PostTile extends StatelessWidget {
  final Post post;
  final DateTime now;
  const PostTile({super.key, required this.post, required this.now});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const meta = TextStyle(color: kSlate, fontSize: 12);
    return Semantics(
      button: true,
      child: _tile(context, l, meta),
    );
  }

  Widget _tile(BuildContext context, AppLocalizations l, TextStyle meta) {
    return InkWell(
      onTap: () => context.push('/community/post/${post.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              postCategoryLabel(l, post.category),
              style: const TextStyle(
                color: kBrandBlueDeep,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              post.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: kInk,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              post.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: kCharcoal, fontSize: 14),
            ),
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                post.tags.map((t) => '#$t').join(' '),
                style: const TextStyle(color: kSlate, fontSize: 12),
              ),
            ],
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l.communityAuthor(post.petName)} · ${timeAgo(l, post.createdAt, now)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: meta,
                  ),
                ),
                const Icon(LucideIcons.messageCircle, size: 14, color: kSlate),
                const SizedBox(width: 3),
                Text('${post.commentCount}', style: meta),
                const SizedBox(width: 10),
                const Icon(LucideIcons.thumbsUp, size: 14, color: kSlate),
                const SizedBox(width: 3),
                Text('${post.likeCount}', style: meta),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
