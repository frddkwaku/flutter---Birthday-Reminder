import 'package:birthday_app/providers_Model/appRouter.dart';
import 'package:birthday_app/providers_Model/helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> initializeNotification() async {
  const AndroidInitializationSettings andriodSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings settings = InitializationSettings(
    android: andriodSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(settings);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TimezoneHelper.initializeTimeZones();
  await requestPermissions();
  await initializeNotification();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routerConfig: router,
    );
  }
}
