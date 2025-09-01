import 'package:flutter/material.dart';
import 'package:lekhapal/app/presentation/views/dashboard.dart';
import 'package:lekhapal/app/theme/app_theme.dart';
import 'app/new/invoice_app.dart';
import 'app/presentation/views/splash_screen.dart';

void main() {
  runApp(InvoiceApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  ThemeMode mode(){
    if(isDarkMode == true) return ThemeMode.dark;
    else return ThemeMode.dark;
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Invoice Generator',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode?ThemeMode.dark:ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
