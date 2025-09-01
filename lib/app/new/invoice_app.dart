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
import 'screens/forms/add_client_form.dart';
import 'screens/forms/add_transport_form.dart';
import 'screens/forms/add_item_form.dart';
import 'screens/forms/add_tax_rate_form.dart';
import 'screens/details/client_details_screen.dart';
import 'screens/details/transport_details_screen.dart';
import 'screens/details/item_details_screen.dart';
import 'screens/invoices/create_invoice_screen.dart';
import 'screens/invoices/view_invoice_screen.dart';

class InvoiceApp extends StatefulWidget {
  const InvoiceApp({Key? key}) : super(key: key);

  @override
  State<InvoiceApp> createState() => _InvoiceAppState();
}

class _InvoiceAppState extends State<InvoiceApp> {
  final ThemeProvider _themeProvider = ThemeProvider();

  void _toggleTheme() {
    _themeProvider.toggleTheme();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeProviderWidget(
      provider: _themeProvider,
      child: AnimatedBuilder(
        animation: _themeProvider,
        builder: (context, child) {
          return MaterialApp(
            title: 'Invoice Generator',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            initialRoute: '/',
            routes: {
              '/': (context) => SplashScreen(onInitializationComplete: () {
                Navigator.of(context).pushReplacementNamed('/login');
              }),
              '/login': (context) => LoginScreen(onLoginSuccess: () {
                Navigator.of(context).pushReplacementNamed('/dashboard');
              }, onRegisterTap: () {
                Navigator.of(context).pushNamed('/register');
              }),
              '/register': (context) => RegisterScreen(onRegisterSuccess: () {
                Navigator.of(context).pushReplacementNamed('/dashboard');
              }, onLoginTap: () {
                Navigator.of(context).pop();
              }),
              '/dashboard': (context) => DashboardScreen(
                onToggleTheme: _toggleTheme,
                onViewProfile: () => Navigator.of(context).pushNamed('/profile'),
                onLogout: () => Navigator.of(context).pushReplacementNamed('/login'),
                onNavigateToClients: () => Navigator.of(context).pushNamed('/clients'),
                onNavigateToAnalytics: () => Navigator.of(context).pushNamed('/analytics'),
                onNavigateToTaxSettings: () => Navigator.of(context).pushNamed('/taxSettings'),
              ),
              '/clients': (context) => ClientListScreen(onBack: () => Navigator.of(context).pop()),
              '/profile': (context) => ProfileScreen(onBack: () => Navigator.of(context).pop(), onLogout: () => Navigator.of(context).pushReplacementNamed('/login')),
              '/analytics': (context) => AnalyticsScreen(onBack: () => Navigator.of(context).pop()),
              '/taxSettings': (context) => TaxSettingsScreen(onBack: () => Navigator.of(context).pop()),
              '/createInvoice': (context) => CreateInvoiceScreen(),
            },
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/add-client':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => AddClientForm(
                      client: args?['client'],
                      isEdit: args?['isEdit'] ?? false,
                    ),
                    settings: settings,
                  );
                case '/add-transport':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => AddTransportForm(
                      transport: args?['transport'],
                      isEdit: args?['isEdit'] ?? false,
                    ),
                    settings: settings,
                  );
                case '/add-item':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => AddItemForm(
                      item: args?['item'],
                      isEdit: args?['isEdit'] ?? false,
                    ),
                    settings: settings,
                  );
                case '/add-tax-rate':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => AddTaxRateForm(
                      taxRate: args?['taxRate'],
                      isEdit: args?['isEdit'] ?? false,
                    ),
                    settings: settings,
                  );
                case '/client-details':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => ClientDetailsScreen(
                      client: args ?? {},
                    ),
                    settings: settings,
                  );
                case '/transport-details':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => TransportDetailsScreen(
                      transport: args ?? {},
                    ),
                    settings: settings,
                  );
                case '/item-details':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => ItemDetailsScreen(
                      item: args ?? {},
                    ),
                    settings: settings,
                  );
                case '/view-invoice':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => ViewInvoiceScreen(
                      invoice: args ?? {},
                    ),
                    settings: settings,
                  );
                default:
                  return MaterialPageRoute(
                    builder: (context) => SplashScreen(onInitializationComplete: () {
                      Navigator.of(context).pushReplacementNamed('/login');
                    }),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
