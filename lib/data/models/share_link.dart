/// 수의사 공유 링크. 웹 대시보드 주소는 [url]이다.
class ShareLink {
  final String id;
  final String petId;
  final String token;
  final int days;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? revokedAt;
  final DateTime? lastViewedAt;
  final int viewCount;

  const ShareLink({
    required this.id,
    required this.petId,
    required this.token,
    required this.days,
    required this.createdAt,
    required this.expiresAt,
    this.revokedAt,
    this.lastViewedAt,
    this.viewCount = 0,
  });

  /// 웹 메티의 공유 대시보드 주소.
  static const webBase = 'https://mettieapp.com/dashboard/';

  String get url => '$webBase$token';

  bool isActiveAt(DateTime now) => revokedAt == null && expiresAt.isAfter(now);

  factory ShareLink.fromJson(Map<String, dynamic> json) {
    DateTime? t(String k) =>
        json[k] == null ? null : DateTime.parse(json[k] as String).toLocal();
    return ShareLink(
      id: json['id'] as String,
      petId: json['pet_id'] as String,
      token: json['token'] as String,
      days: json['days'] as int,
      createdAt: t('created_at')!,
      expiresAt: t('expires_at')!,
      revokedAt: t('revoked_at'),
      lastViewedAt: t('last_viewed_at'),
      viewCount: json['view_count'] as int? ?? 0,
    );
  }
}
