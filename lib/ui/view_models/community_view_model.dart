import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/post.dart';
import '../../data/repositories/community_repository.dart';

/// 목록 조건. 둘 다 null이면 전체.
typedef PostQuery = ({PostCategory? category, String? tag});

final communityQueryProvider =
    NotifierProvider<CommunityQueryNotifier, PostQuery>(
      CommunityQueryNotifier.new,
    );

class CommunityQueryNotifier extends Notifier<PostQuery> {
  @override
  PostQuery build() => (category: null, tag: null);

  void setCategory(PostCategory? c) => state = (category: c, tag: state.tag);
  void setTag(String? t) => state = (category: state.category, tag: t);
}

final postsProvider = FutureProvider<List<Post>>((ref) {
  final q = ref.watch(communityQueryProvider);
  return ref
      .watch(communityRepositoryProvider)
      .fetchPosts(category: q.category, tag: q.tag);
});

final postProvider = FutureProvider.family<Post?, String>((ref, id) {
  return ref.watch(communityRepositoryProvider).fetchPost(id);
});

final commentsProvider = FutureProvider.family<List<PostComment>, String>((
  ref,
  postId,
) {
  return ref.watch(communityRepositoryProvider).fetchComments(postId);
});

final postLikedProvider = FutureProvider.family<bool, String>((ref, postId) {
  return ref.watch(communityRepositoryProvider).isLiked(postId);
});

final communityAgreedProvider = FutureProvider<bool>((ref) {
  return ref.watch(communityRepositoryProvider).hasAgreedToRules();
});
