import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// Khởi tạo notification service
  static Future<void> initialize() async {
    print('🔔 Initializing notification service...');
    
    // Khởi tạo timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));

    // Android settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Request permissions (Android 13+)
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    print('✅ Notification service initialized');
  }

  /// Xử lý khi user tap vào notification
  static void _onNotificationTap(NotificationResponse response) {
    print('🔔 Notification tapped: ${response.payload}');
    // TODO: Navigate to practice screen
  }

  /// Schedule daily reminder
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    print('⏰ Scheduling daily reminder at $hour:$minute');

    // Hủy notification cũ
    await _notifications.cancel(0);

    // Tạo thời gian nhắc nhở
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Nếu thời gian đã qua trong hôm nay, lên lịch cho ngày mai
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    print('📅 Next notification: $scheduledDate');

    // Android details
    const androidDetails = AndroidNotificationDetails(
      'daily_reminder',
      'Daily Study Reminder',
      channelDescription: 'Nhắc nhở học tập hàng ngày',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    // iOS details
    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Schedule notification
    await _notifications.zonedSchedule(
      0, // notification id
      '⏰ Đến giờ học rồi!', // title
      'Hãy dành 15 phút luyện tập TOEIC hôm nay nhé! 💪', // body
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // ✅ Repeat daily
    );

    // Lưu settings
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminder_enabled', true);
    await prefs.setInt('reminder_hour', hour);
    await prefs.setInt('reminder_minute', minute);

    print('✅ Daily reminder scheduled');
  }

  /// Hủy reminder
  static Future<void> cancelReminder() async {
    print('🔕 Cancelling reminder...');
    await _notifications.cancel(0);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminder_enabled', false);
    
    print('✅ Reminder cancelled');
  }

  /// Kiểm tra reminder có được bật không
  static Future<bool> isReminderEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('reminder_enabled') ?? false;
  }

  /// Lấy thời gian reminder
  static Future<Map<String, int>?> getReminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('reminder_enabled') ?? false;
    
    if (!enabled) return null;
    
    return {
      'hour': prefs.getInt('reminder_hour') ?? 20,
      'minute': prefs.getInt('reminder_minute') ?? 0,
    };
  }

  /// Test notification (để kiểm tra)
  static Future<void> showTestNotification() async {
    print('🧪 Showing test notification...');
    
    const androidDetails = AndroidNotificationDetails(
      'test',
      'Test Notification',
      channelDescription: 'Test notification',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      999,
      '🧪 Test Notification',
      'Nếu bạn thấy thông báo này, notification đã hoạt động!',
      details,
    );
  }
}