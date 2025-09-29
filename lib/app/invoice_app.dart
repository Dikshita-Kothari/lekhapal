import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/clients/client_list_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/backup/backup_screen.dart';
import 'screens/tax_settings/tax_settings_screen.dart';
import 'screens/tax_settings/tax_details_screen.dart';
import 'screens/forms/add_client_form.dart';
import 'screens/forms/add_transport_form.dart';
import 'screens/forms/add_item_form.dart';
import 'screens/forms/add_tax_rate_form.dart';
import 'screens/details/client_details_screen.dart';
import 'screens/details/transport_details_screen.dart';
import 'screens/details/item_details_screen.dart';
import 'screens/invoices/create_invoice_screen.dart';
import 'screens/invoices/view_invoice_screen.dart';
import 'screens/invoices/invoice_list_screen.dart';
import 'screens/transports/transport_list_screen.dart';
import 'screens/items/item_list_screen.dart';
import 'screens/settings/template_settings_screen.dart';
import 'screens/templates/template_preview_screen.dart';
import 'models/client.dart';
import 'models/transport.dart';
import 'models/product.dart';
import 'models/tax_rate.dart';
import 'models/Invoice.dart';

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
              '/': (context) => const SplashScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/dashboard': (context) => const DashboardScreen(),
              '/clients': (context) => const ClientListScreen(),
              '/transports': (context) => const TransportListScreen(),
              '/items': (context) => const ItemListScreen(),
              '/invoices': (context) => const InvoiceListScreen(),
              '/addClient': (context) => const AddClientForm(),
              '/addTransport': (context) => const AddTransportForm(),
              '/addItem': (context) => const AddItemForm(),
              '/addTaxRate': (context) => const AddTaxRateForm(),
              '/profile': (context) => const ProfileScreen(),
              '/editProfile': (context) => const EditProfileScreen(),
              '/analytics': (context) => const AnalyticsScreen(),
              '/backup': (context) => const BackupScreen(),
              '/taxSettings': (context) => const TaxSettingsScreen(),
              '/templateSettings': (context) => const TemplateSettingsScreen(),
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
                      item: args?['product'],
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
                      client: args?['client'] as Client,
                    ),
                    settings: settings,
                  );
                case '/transport-details':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => TransportDetailsScreen(
                      transport: args?['transport'] as Transport,
                    ),
                    settings: settings,
                  );
                case '/item-details':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => ItemDetailsScreen(
                      product: args?['product'] as Product,
                    ),
                    settings: settings,
                  );
                case '/view-invoice':
                  final invoice = settings.arguments as Invoice;
                  return MaterialPageRoute(
                    builder: (context) => ViewInvoiceScreen(
                      invoice: invoice,
                    ),
                    settings: settings,
                  );
                case '/tax-details':
                  final args = settings.arguments as TaxRate?;
                  return MaterialPageRoute(
                    builder: (context) => TaxDetailsScreen(
                      taxRate: args!,
                    ),
                    settings: settings,
                  );
                case '/tax-rate-details':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => TaxDetailsScreen(
                      taxRate: args?['taxRate'] as TaxRate,
                    ),
                    settings: settings,
                  );
                case '/createInvoice':
                  final invoice = settings.arguments as Invoice?;
                  return MaterialPageRoute(
                    builder: (context) => CreateInvoiceScreen(
                      invoice: invoice,
                    ),
                    settings: settings,
                  );
                case '/templatePreview':
                  final args = settings.arguments as Map<String, dynamic>?;
                  return MaterialPageRoute(
                    builder: (context) => TemplatePreviewScreen(
                      template: args?['template'],
                      invoice: args?['invoice'],
                    ),
                    settings: settings,
                  );
                default:
                  return MaterialPageRoute(
                    builder: (context) => const SplashScreen(),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
