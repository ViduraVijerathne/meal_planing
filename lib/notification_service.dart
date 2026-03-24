import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'user_profile.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const int _breakfastId = 1001;
  static const int _lunchId = 1002;
  static const int _dinnerId = 1003;
  static const int _weeklyCheckInId = 1004;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();
    try {
      final timezoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneName.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
    );

    await _plugin.initialize(settings: initializationSettings);
    await _requestPermissions();
    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> syncForProfile(UserProfile profile) async {
    await initialize();
    await cancelManagedNotifications();

    if (!profile.remindersEnabled) {
      return;
    }

    await _scheduleDailyReminder(
      id: _breakfastId,
      title: 'Breakfast reminder',
      body: 'Time for your FitViora breakfast plan.',
      timeString: profile.breakfastReminderTime,
    );
    await _scheduleDailyReminder(
      id: _lunchId,
      title: 'Lunch reminder',
      body: 'Your lunch window is here. Check today\'s meal plan.',
      timeString: profile.lunchReminderTime,
    );
    await _scheduleDailyReminder(
      id: _dinnerId,
      title: 'Dinner reminder',
      body: 'Log your dinner choice and stay on target tonight.',
      timeString: profile.dinnerReminderTime,
    );
    await _scheduleWeeklyReminder(
      id: _weeklyCheckInId,
      title: 'Weekly weight check-in',
      body: 'Update your weight this week to keep your progress accurate.',
      dayCode: profile.weeklyReminderDay,
      timeString: profile.weeklyReminderTime,
    );
  }

  Future<void> cancelManagedNotifications() async {
    for (final id in const [
      _breakfastId,
      _lunchId,
      _dinnerId,
      _weeklyCheckInId,
    ]) {
      await _plugin.cancel(id: id);
    }
  }

  Future<void> _scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required String timeString,
  }) async {
    final time = _parseTime(timeString);
    final scheduledDate = _nextTimeOfDay(time.hour, time.minute);

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleWeeklyReminder({
    required int id,
    required String title,
    required String body,
    required String dayCode,
    required String timeString,
  }) async {
    final time = _parseTime(timeString);
    final weekday = _weekdayFromCode(dayCode);
    final scheduledDate = _nextWeekdayTime(
      weekday: weekday,
      hour: time.hour,
      minute: time.minute,
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'fitviora_reminders',
        'FitViora Reminders',
        channelDescription: 'Meal reminders and weekly progress reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );
  }

  _TimeOfDayValue _parseTime(String value) {
    final parts = value.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts.first) ?? 8 : 8;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return _TimeOfDayValue(hour: hour, minute: minute);
  }

  int _weekdayFromCode(String value) {
    switch (value.toUpperCase()) {
      case 'MON':
        return DateTime.monday;
      case 'TUE':
        return DateTime.tuesday;
      case 'WED':
        return DateTime.wednesday;
      case 'THU':
        return DateTime.thursday;
      case 'FRI':
        return DateTime.friday;
      case 'SAT':
        return DateTime.saturday;
      default:
        return DateTime.sunday;
    }
  }

  tz.TZDateTime _nextTimeOfDay(int hour, int minute) {
    var scheduledDate = tz.TZDateTime(
      tz.local,
      tz.TZDateTime.now(tz.local).year,
      tz.TZDateTime.now(tz.local).month,
      tz.TZDateTime.now(tz.local).day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  tz.TZDateTime _nextWeekdayTime({
    required int weekday,
    required int hour,
    required int minute,
  }) {
    var scheduledDate = _nextTimeOfDay(hour, minute);

    while (scheduledDate.weekday != weekday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}

class _TimeOfDayValue {
  const _TimeOfDayValue({required this.hour, required this.minute});

  final int hour;
  final int minute;
}
