import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class NotificationHelper {
  static Future<void> scheduleBirthdayNotifications({
    required int id,
    required String name,
    required DateTime birthdate,
  }) async {
    DateTime now = DateTime.now();
    DateTime thisYearBirthday = DateTime(
      now.year,
      birthdate.month,
      birthdate.day,
    );
    if (thisYearBirthday.isBefore(now)) {
      thisYearBirthday = DateTime(now.year + 1, birthdate.month, birthdate.day);
    }

    final remainders = [
      thisYearBirthday.subtract(const Duration(days: 30)),
      thisYearBirthday.subtract(const Duration(days: 7)),
      thisYearBirthday,
    ];

    for (int i = 0; i < remainders.length; i++) {
      final remainderDate = remainders[i];
      if (remainderDate.isAfter(now)) {
        await flutterLocalNotificationsPlugin.zonedSchedule(
          id + i,
          "Birthday Remainder",
          "$name's birthday is coming on",
          tz.TZDateTime.from(remainderDate, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'birthday_channel',
              'Birthday Notifications',
              channelDescription: 'Remainder of upcoming birthday',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dateAndTime,
        );
      }
    }
  }
}
