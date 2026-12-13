import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_error.dart';
import '../models/post.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(Supabase.instance.client);
});

/// 이미 신고한 글·댓글을 다시 신고했을 때 (unique 위반).
class AlreadyReportedException implements Exception {
  const AlreadyReportedException();
}

/// 커뮤니티 게시판. 숨김·차단 필터는 RLS가 처리하므로 여기서는 조건만 건다.
class CommunityRepository {
  final SupabaseClient _client;

  CommunityRepository(this._client);

  String? get _uid => _client.auth.currentUser?.id;

  Future<bool> hasAgreedToRules() async {
    final uid = _uid;
    if (uid == null) return false;
    final row = await _client
        .from('users')
        .select('community_agreed_at')
        .eq('id', uid)
        .maybeSingle();
    return row?['community_agreed_at'] != null;
  }

  Future<void> agreeToRules() async {
    try {
      await _client.rpc('agree_community_rules');
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  /// 최신순 글 목록. [category]·[tag]가 있으면 거기에 맞는 글만.
  Future<List<Post>> fetchPosts({
    PostCategory? category,
    String? tag,
    int limit = 50,
  }) async {
    var q = _client.from('posts').select().eq('hidden', false);
    if (category != null) q = q.eq('category', category.name);
    if (tag != null) q = q.contains('tags', [tag]);
    final rows = await q.order('created_at', ascending: false).limit(limit);
    return rows.map(Post.fromJson).toList();
  }

  Future<Post?> fetchPost(String id) async {
    final row = await _client.from('posts').select().eq('id', id).maybeSingle();
    return row == null ? null : Post.fromJson(row);
  }

  Future<String> createPost({
    required String petName,
    required String? petSpecies,
    required PostCategory category,
    required String title,
    required String body,
    required List<String> tags,
  }) async {
    try {
      final row = await _client
          .from('posts')
          .insert({
            'pet_name': petName,
            'pet_species': petSpecies,
            'category': category.name,
            'title': title,
            'body': body,
            'tags': tags,
          })
          .select('id')
          .single();
      return row['id'] as String;
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  Future<void> deletePost(String id) async {
    try {
      await _client.from('posts').delete().eq('id', id);
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  Future<List<PostComment>> fetchComments(String postId) async {
    final rows = await _client
        .from('comments')
        .select()
        .eq('post_id', postId)
        .eq('hidden', false)
        .order('created_at')
        .limit(300);
    return rows.map(PostComment.fromJson).toList();
  }

  Future<void> addComment(String postId, String petName, String body) async {
    try {
      await _client.from('comments').insert({
        'post_id': postId,
        'pet_name': petName,
        'body': body,
      });
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  Future<void> deleteComment(String id) async {
    try {
      await _client.from('comments').delete().eq('id', id);
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  Future<bool> isLiked(String postId) async {
    final uid = _uid;
    if (uid == null) return false;
    final row = await _client
        .from('post_likes')
        .select('post_id')
        .eq('post_id', postId)
        .eq('user_id', uid)
        .maybeSingle();
    return row != null;
  }

  Future<void> setLiked(String postId, bool liked) async {
    try {
      if (liked) {
        await _client.from('post_likes').insert({'post_id': postId});
      } else {
        await _client
            .from('post_likes')
            .delete()
            .eq('post_id', postId)
            .eq('user_id', _uid ?? '');
      }
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  /// 글 또는 댓글 신고. 3명이 신고하면 서버 트리거가 숨긴다.
  Future<void> report({
    String? postId,
    String? commentId,
    required ReportReason reason,
  }) async {
    try {
      await _client.from('content_reports').insert({
        'post_id': postId,
        'comment_id': commentId,
        'reason': reason.name,
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') throw const AlreadyReportedException();
      throw AppException(AppErrorCode.saveFailed, e);
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  Future<void> block(String userId) async {
    try {
      await _client.from('user_blocks').insert({'blocked_id': userId});
    } on PostgrestException catch (e) {
      // 이미 차단한 사람이면 그대로 둔다
      if (e.code != '23505') throw AppException(AppErrorCode.saveFailed, e);
    }
  }
}
