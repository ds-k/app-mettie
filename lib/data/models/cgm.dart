/// 연속 혈당(CGM) 한 값. LibreLinkUp 연결이나 LibreView 파일에서 온다.
class CgmReading {
  /// 분 단위로 자른 측정 시각 (로컬)
  final DateTime recordedAt;
  final int valueMgdl;

  /// LibreLinkUp 추세 화살표 1 급하강 · 2 하강 · 3 유지 · 4 상승 · 5 급상승. 파일에는 없다
  final int? trend;

  /// 'librelinkup' | 'libreview_csv'
  final String source;

  const CgmReading({
    required this.recordedAt,
    required this.valueMgdl,
    this.trend,
    this.source = 'librelinkup',
  });

  factory CgmReading.fromJson(Map<String, dynamic> json) => CgmReading(
    recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
    valueMgdl: (json['value_mgdl'] as num).toInt(),
    trend: (json['trend'] as num?)?.toInt(),
    source: json['source'] as String? ?? 'librelinkup',
  );

  /// 앱이 넣을 수 있는 칼럼만 (파일 가져오기)
  Map<String, dynamic> toInsertJson(String petId) => {
    'pet_id': petId,
    'recorded_at': recordedAt.toUtc().toIso8601String(),
    'value_mgdl': valueMgdl,
    'source': source,
  };

  @override
  bool operator ==(Object other) =>
      other is CgmReading &&
      other.recordedAt == recordedAt &&
      other.valueMgdl == valueMgdl &&
      other.trend == trend &&
      other.source == source;

  @override
  int get hashCode => Object.hash(recordedAt, valueMgdl, trend, source);
}

enum CgmConnectionStatus { active, reauthRequired, error }

/// 펫의 LibreLinkUp 연결 상태. 토큰은 서버에만 있다.
class CgmConnection {
  final String id;
  final String petId;
  final String? accountHint;
  final String? patientName;
  final CgmConnectionStatus status;
  final String? lastError;
  final DateTime? lastSyncedAt;
  final DateTime? lastReadingAt;

  const CgmConnection({
    required this.id,
    required this.petId,
    this.accountHint,
    this.patientName,
    required this.status,
    this.lastError,
    this.lastSyncedAt,
    this.lastReadingAt,
  });

  factory CgmConnection.fromJson(Map<String, dynamic> json) {
    DateTime? time(String key) => json[key] == null
        ? null
        : DateTime.parse(json[key] as String).toLocal();
    return CgmConnection(
      id: json['id'] as String,
      petId: json['pet_id'] as String,
      accountHint: json['account_hint'] as String?,
      patientName: json['patient_name'] as String?,
      status: switch (json['status']) {
        'reauth_required' => CgmConnectionStatus.reauthRequired,
        'error' => CgmConnectionStatus.error,
        _ => CgmConnectionStatus.active,
      },
      lastError: json['last_error'] as String?,
      lastSyncedAt: time('last_synced_at'),
      lastReadingAt: time('last_reading_at'),
    );
  }
}
