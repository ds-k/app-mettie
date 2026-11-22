import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/post.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/community_repository.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../view_models/community_view_model.dart';
import '../../view_models/dashboard_view_model.dart';
import 'community_rules.dart';

enum _MenuAction { delete, report, block }

/// 글 상세: 본문, 태그, 좋아요, 댓글. ⋯ 메뉴에서 신고·차단(남의 글) 또는 삭제(내 글).
class PostDetailView extends ConsumerStatefulWidget {
  final String postId;
  const PostDetailView({super.key, required this.postId});

  @override
  ConsumerState<PostDetailView> createState() => _PostDetailViewState();
}

class _PostDetailViewState extends ConsumerState<PostDetailView> {
  final _comment = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  /// 글·댓글 공통 메뉴 동작. 끝나면 목록과 상세를 다시 불러온다.
  Future<void> _act(
    _MenuAction action, {
    required String authorId,
    required String petName,
    String? postId,
    String? commentId,
  }) async {
    final l = context.l10n;
    final repo = ref.read(communityRepositoryProvider);
    try {
      switch (action) {
        case _MenuAction.delete:
          final ok = await showDialog<bool>(
            context: context,
            builder: (d) => AlertDialog(
              content: Text(l.communityDeleteConfirm),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(d, false),
                  child: Text(l.commonCancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(d, true),
                  style: TextButton.styleFrom(foregroundColor: kBrandError),
                  child: Text(l.commonDelete),
                ),
              ],
            ),
          );
          if (ok != true) return;
          if (commentId != null) {
            await repo.deleteComment(commentId);
          } else {
            await repo.deletePost(postId!);
            ref.invalidate(postsProvider);
            if (mounted) context.pop();
            return;
          }
        case _MenuAction.report:
          final reason = await showReportSheet(context);
          if (reason == null) return;
          await repo.report(
            postId: commentId == null ? postId : null,
            commentId: commentId,
            reason: reason,
          );
          _snack(l.communityReported);
        case _MenuAction.block:
          await repo.block(authorId);
          _snack(l.communityBlocked);
          ref.invalidate(postsProvider);
          // 차단한 사람의 글이면 상세를 닫는다
          if (commentId == null && mounted) {
            context.pop();
            return;
          }
      }
    } on AlreadyReportedException {
      _snack(l.communityAlreadyReported);
    } catch (e) {
      _snack(errorMessage(l, e));
    }
    ref.invalidate(commentsProvider(widget.postId));
    ref.invalidate(postProvider(widget.postId));
  }

  Widget _menu({
    required bool mine,
    required String authorId,
    required String petName,
    String? postId,
    String? commentId,
  }) {
    final l = context.l10n;
    return PopupMenuButton<_MenuAction>(
      icon: const Icon(LucideIcons.ellipsis, color: kSlate, size: 20),
      onSelected: (a) => _act(
        a,
        authorId: authorId,
        petName: petName,
        postId: postId,
        commentId: commentId,
      ),
      itemBuilder: (_) => mine
          ? [
              PopupMenuItem(
                value: _MenuAction.delete,
                child: Text(l.commonDelete),
              ),
            ]
          : [
              PopupMenuItem(
                value: _MenuAction.report,
                child: Text(l.communityReport),
              ),
              PopupMenuItem(
                value: _MenuAction.block,
                child: Text(l.communityBlock(petName)),
              ),
            ],
    );
  }

  Future<void> _toggleLike(Post post, bool liked) async {
    try {
      await ref.read(communityRepositoryProvider).setLiked(post.id, !liked);
    } catch (e) {
      if (mounted) _snack(errorMessage(context.l10n, e));
    }
    ref.invalidate(postLikedProvider(post.id));
    ref.invalidate(postProvider(post.id));
    ref.invalidate(postsProvider);
  }

  Future<void> _send() async {
    final l = context.l10n;
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    final pet = ref.read(currentPetProvider);
    if (pet == null) {
      _snack(l.trendsAddPetFirst);
      return;
    }
    if (!await ensureCommunityAgreed(context, ref)) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .addComment(widget.postId, pet.name, text);
      _comment.clear();
      if (mounted) FocusScope.of(context).unfocus();
      ref.invalidate(commentsProvider(widget.postId));
      ref.invalidate(postsProvider);
    } catch (e) {
      if (mounted) _snack(errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final post = ref.watch(postProvider(widget.postId));
    final comments = ref.watch(commentsProvider(widget.postId)).value ?? [];
    final liked = ref.watch(postLikedProvider(widget.postId)).value ?? false;
    final myId = ref.watch(currentUserProvider.select((u) => u?.id));
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final p = post.value;

    return Scaffold(
      backgroundColor: kCanvas,
      appBar: AppBar(
        backgroundColor: kCanvas,
        surfaceTintColor: Colors.transparent,
        title: p == null
            ? null
            : Text(
                postCategoryLabel(l, p.category),
                style: const TextStyle(fontSize: 16, color: kInk),
              ),
        actions: [
          if (p != null)
            _menu(
              mine: p.authorId == myId,
              authorId: p.authorId,
              petName: p.petName,
              postId: p.id,
            ),
        ],
      ),
      body: p == null
          ? Center(
              child: post.isLoading
                  ? const CircularProgressIndicator(color: kBrandBlue)
                  : Text(
                      l.commonLoadError,
                      style: const TextStyle(color: kSlate),
                    ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      if (p.hidden)
                        _Notice(text: l.communityPostHidden, warn: true),
                      Text(
                        p.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${l.communityAuthor(p.petName)} · ${timeAgo(l, p.createdAt, now)}',
                        style: const TextStyle(color: kSlate, fontSize: 13),
                      ),
                      if (p.category == PostCategory.health) ...[
                        const SizedBox(height: 12),
                        _Notice(text: l.communityHealthNotice),
                      ],
                      const SizedBox(height: 14),
                      SelectableText(
                        p.body,
                        style: const TextStyle(
                          color: kCharcoal,
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                      if (p.tags.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final t in p.tags)
                              ActionChip(
                                label: Text('#$t'),
                                onPressed: () {
                                  ref
                                      .read(communityQueryProvider.notifier)
                                      .setTag(t);
                                  context.pop();
                                },
                                backgroundColor: kSurfaceSoft,
                                side: BorderSide.none,
                                labelStyle: const TextStyle(
                                  color: kCharcoal,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _toggleLike(p, liked),
                            icon: Icon(
                              LucideIcons.thumbsUp,
                              size: 16,
                              color: liked ? kBrandBlueDeep : kSlate,
                            ),
                            label: Text(
                              '${p.likeCount}',
                              style: TextStyle(
                                color: liked ? kBrandBlueDeep : kSlate,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: liked ? kBrandBlue : kHairline,
                              ),
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32, color: kHairline),
                      Text(
                        l.communityComments(comments.length),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                      if (comments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            l.communityNoComments,
                            style: const TextStyle(color: kSlate),
                          ),
                        ),
                      for (final c in comments)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${l.communityAuthor(c.petName)} · ${timeAgo(l, c.createdAt, now)}',
                                      style: const TextStyle(
                                        color: kSlate,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      c.body,
                                      style: const TextStyle(
                                        color: kInk,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _menu(
                                mine: c.authorId == myId,
                                authorId: c.authorId,
                                petName: c.petName,
                                postId: p.id,
                                commentId: c.id,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (!p.hidden)
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: kHairline)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _comment,
                              minLines: 1,
                              maxLines: 4,
                              maxLength: 1000,
                              decoration: InputDecoration(
                                hintText: l.communityCommentHint,
                                counterText: '',
                                isDense: true,
                                filled: true,
                                fillColor: kSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: l.editorPost,
                            onPressed: _sending ? null : _send,
                            icon: const Icon(
                              LucideIcons.send,
                              color: kBrandBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Notice extends StatelessWidget {
  final String text;
  final bool warn;
  const _Notice({required this.text, this.warn = false});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 4),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: warn ? kStatusWarnSoft : kBrandBlueSoft,
      borderRadius: BorderRadius.circular(kRadiusLg),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: warn ? kStatusWarn : kBrandBlueDeep,
        fontSize: 13,
      ),
    ),
  );
}
