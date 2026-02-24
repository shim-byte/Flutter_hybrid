import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:clevertap_plugin/clevertap_plugin.dart';
import 'screens/login_screen.dart';
import 'screens/events_screen.dart';
import 'theme/app_theme.dart';
import 'dart:io' show Platform;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  CleverTapPlugin.setDebugLevel(3); // Set CleverTap debug level

  // Create a notification channel for Android
  // For iOS, ensure you have requested notification permissions.
  if (Platform.isAndroid) {
    CleverTapPlugin.createNotificationChannel(
        "flutter_test_channel", // Channel ID
        "Flutter Test Channel", // Channel Name
        "Channel for CleverTap Flutter Test App", // Channel Description
        3, // Importance level (3 = default)
        true // Show badge
        );
  }
  // It's good practice to initialize inbox if you plan to use it.
  CleverTapPlugin.initializeInbox();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Set status bar style to light content for dark theme
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.black, // For Android
      statusBarBrightness: Brightness.dark, // For iOS
    ));

    return MaterialApp(
      title: 'CleverTap Test App',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/events': (context) => const EventsScreen(),
      },
    );
  }
} 