import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/care.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import 'models/care_schedule.dart';

final careRemindersProvider = Provider<CareReminders>((ref) {
  return CareReminders(FlutterLocalNotificationsPlugin());
});

/// 건강 일정 예정일 아침에 기기 알림을 띄운다 (서버 푸시 없이 기기에서 예약).
/// 일정이 바뀔 때마다 예약을 전부 지우고 다시 건다.
class CareReminders {
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _permissionAsked = false;

  CareReminders(this._plugin);

  Future<void> _init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // 권한은 일정이 생겼을 때 묻는다
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  Future<void> _askPermission() async {
    if (_permissionAsked) return;
    _permissionAsked = true;
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  /// [items]: 진행 중 일정과 펫 이름.
  Future<void> sync(
    List<(CareSchedule, String)> items,
    AppLocalizations l,
  ) async {
    if (kIsWeb) return;
    await _init();
    final reminders = careRemindersToSchedule([
      for (final (s, pet) in items) (s, (s, pet)),
    ], DateTime.now());
    if (reminders.isNotEmpty) await _askPermission();

    await _plugin.cancelAllPendingNotifications();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'care_schedule',
        l.careNotifyChannel,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (final (at, (s, pet)) in reminders) {
      await _plugin.zonedSchedule(
        // 일정 ID에서 만든 고정 번호. 같은 일정은 다시 예약해도 같은 알림이다
        id: s.id.hashCode & 0x7fffffff,
        // 절대 시각이 같으면 되므로 UTC로 넘긴다 (기기 시간대 플러그인 없이)
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: l.careNotifyTitle(pet, s.title),
        body: l.careNotifyBody(careKindLabel(l, s.kind)),
      );
    }
    if (kDebugMode) {
      final pending = await _plugin.pendingNotificationRequests();
      debugPrint('건강 일정 알림 예약: ${pending.length}건');
    }
  }
}
