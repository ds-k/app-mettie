import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_error.dart';
import '../models/share_link.dart';

final shareLinkRepositoryProvider = Provider<ShareLinkRepository>((ref) {
  return ShareLinkRepository(Supabase.instance.client);
});

class ShareLinkRepository {
  final SupabaseClient _client;

  ShareLinkRepository(this._client);

  /// 펫의 공유 링크 (최신순). 끊거나 만료된 것도 함께 온다.
  Future<List<ShareLink>> fetch(String petId) async {
    final rows = await _client
        .from('pet_share_links')
        .select()
        .eq('pet_id', petId)
        .order('created_at', ascending: false)
        .limit(20);
    return rows.map(ShareLink.fromJson).toList();
  }

  /// 새 링크. 토큰과 만료일(30일)은 서버가 정한다.
  Future<ShareLink> create(String petId, int days) async {
    try {
      final row = await _client
          .from('pet_share_links')
          .insert({'pet_id': petId, 'days': days})
          .select()
          .single();
      return ShareLink.fromJson(row);
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }

  /// 링크를 끊는다. 이미 연 사람도 다음부터는 볼 수 없다.
  Future<void> revoke(String id) async {
    try {
      await _client
          .from('pet_share_links')
          .update({'revoked_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', id);
    } catch (e) {
      throw AppException(AppErrorCode.saveFailed, e);
    }
  }
}
