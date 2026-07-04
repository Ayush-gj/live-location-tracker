import 'package:flutter/material.dart';
import 'providers/theme_provider.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(
    AppThemeProvider(
      notifier: ThemeProvider(),
      child: const TransportTrackerApp(),
    ),
  );
}

class TransportTrackerApp extends StatelessWidget {
  const TransportTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = AppThemeProvider.of(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Public Transport Tracker',
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const MainNavigation(),
    );
  }
}