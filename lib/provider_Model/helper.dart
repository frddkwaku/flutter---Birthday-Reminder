import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> requestPermissions() async {
  final status = await Permission.notification.request();
  if (status.isGranted) {
    print("Notifications permission granted!");
  } else {
    print("Notifications permission denied!");
  }
}

class TimezoneHelper {
  static Future<void> initializeTimeZones() async {
    tz.initializeTimeZones();
    final location = tz.getLocation('Africa/Accra');
    tz.setLocalLocation(location);
  }
}
