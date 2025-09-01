import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/clients/client_list_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/tax_settings/tax_settings_screen.dart';

class InvoiceApp extends StatefulWidget {
  const InvoiceApp({Key? key}) : super(key: key);

  @override
  State<InvoiceApp> createState() => _InvoiceAppState();
}

class _InvoiceAppState extends State<InvoiceApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ThemeProvider(
      isDarkMode: _isDarkMode,
      toggleTheme: _toggleTheme,
      child: MaterialApp(
        title: 'Invoice Generator',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/clients': (context) => const ClientListScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/analytics': (context) => const AnalyticsScreen(),
          '/tax-settings': (context) => const TaxSettingsScreen(),
        },
        onGenerateRoute: (settings) {
          // Handle dynamic routes and unknown routes
          switch (settings.name) {
            case '/client-details':
              final args = settings.arguments as Map<String, dynamic>?;
              return MaterialPageRoute(
                builder: (context) => const ProfileScreen(), // Placeholder
                settings: settings,
              );
            case '/add-client':
              return MaterialPageRoute(
                builder: (context) => const ProfileScreen(), // Placeholder
                settings: settings,
              );
            case '/add-tax-rate':
              return MaterialPageRoute(
                builder: (context) => const ProfileScreen(), // Placeholder
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (context) => const SplashScreen(),
              );
          }
        },
      ),
    );
  }
}
