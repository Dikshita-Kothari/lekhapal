import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekhapal/app/screens/splash_screen.dart';
import 'app/bindings/initial_binding.dart';
import 'app/controllers/auth_controller.dart';
import 'app/controllers/theme_controller.dart';
import 'app/screens/auth/login_screen.dart';
import 'app/screens/auth/register_screen.dart';
import 'app/screens/auth/forgot_password_screen.dart';
import 'app/screens/dashboard/dashboard_screen.dart';
import 'app/screens/clients/client_list_screen.dart';
import 'app/screens/transports/transport_list_screen.dart';
import 'app/screens/items/item_list_screen.dart';
import 'app/screens/invoices/invoice_list_screen.dart';
import 'app/screens/invoices/create_invoice_screen.dart';
import 'app/screens/invoices/view_invoice_screen.dart';
import 'app/screens/analytics/analytics_screen.dart';
import 'app/screens/backup/backup_screen.dart';
import 'app/screens/profile/profile_screen.dart';
import 'app/screens/profile/edit_profile_screen.dart';
import 'app/screens/tax_settings/tax_settings_screen.dart';
import 'app/screens/tax_settings/tax_details_screen.dart';
import 'app/screens/settings/template_settings_screen.dart';
import 'app/screens/forms/add_client_form.dart';
import 'app/screens/forms/add_transport_form.dart';
import 'app/screens/forms/add_item_form.dart';
import 'app/screens/forms/add_tax_rate_form.dart';
import 'app/screens/details/client_details_screen.dart';
import 'app/screens/details/transport_details_screen.dart';
import 'app/screens/details/item_details_screen.dart';
import 'app/theme/app_theme.dart';
import 'app/models/client.dart';
import 'app/models/transport.dart';
import 'app/models/product.dart';
import 'app/models/tax_rate.dart';
import 'app/models/Invoice.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ensure ThemeController is available before building MyApp
  Get.put(ThemeController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final themeController = Get.find<ThemeController>();
      return GetMaterialApp(
        title: 'Lekhapal - Invoice Generator',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode,
        debugShowCheckedModeBanner: false,
        initialBinding: InitialBinding(),
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgotPassword': (context) => const ForgotPasswordScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/clients': (context) => const ClientListScreen(),
          '/transports': (context) => const TransportListScreen(),
          '/items': (context) => const ItemListScreen(),
          '/invoices': (context) => const InvoiceListScreen(),
          '/analytics': (context) => const AnalyticsScreen(),
          '/backup': (context) => const BackupScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/editProfile': (context) => const EditProfileScreen(),
          '/taxSettings': (context) => const TaxSettingsScreen(),
          '/templateSettings': (context) => const TemplateSettingsScreen(),
        },
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/add-client': {
              final args = settings.arguments as Map<String, dynamic>?;
              final client = args != null ? args['client'] as Client? : null;
              final isEdit = args != null ? (args['isEdit'] as bool? ?? false) : false;
              return MaterialPageRoute(
                builder: (_) => AddClientForm(client: client, isEdit: isEdit),
                settings: settings,
              );
            }
            case '/client-details': {
              final args = settings.arguments as Map<String, dynamic>?;
              final client = args != null ? args['client'] as Client : (throw ArgumentError('client required'));
              return MaterialPageRoute(
                builder: (_) => ClientDetailsScreen(client: client),
                settings: settings,
              );
            }
            case '/add-transport': {
              final args = settings.arguments as Map<String, dynamic>?;
              final transport = args != null ? args['transport'] as Transport? : null;
              final isEdit = args != null ? (args['isEdit'] as bool? ?? false) : false;
              return MaterialPageRoute(
                builder: (_) => AddTransportForm(transport: transport, isEdit: isEdit),
                settings: settings,
              );
            }
            case '/transport-details': {
              final args = settings.arguments as Map<String, dynamic>?;
              final transport = args != null ? args['transport'] as Transport : (throw ArgumentError('transport required'));
              return MaterialPageRoute(
                builder: (_) => TransportDetailsScreen(transport: transport),
                settings: settings,
              );
            }
            case '/add-item': {
              final args = settings.arguments as Map<String, dynamic>?;
              final product = args != null ? args['product'] as Product? : null;
              final isEdit = args != null ? (args['isEdit'] as bool? ?? false) : false;
              return MaterialPageRoute(
                builder: (_) => AddItemForm(item: product, isEdit: isEdit),
                settings: settings,
              );
            }
            case '/item-details': {
              final args = settings.arguments as Map<String, dynamic>?;
              final product = args != null ? args['product'] as Product : (throw ArgumentError('product required'));
              return MaterialPageRoute(
                builder: (_) => ItemDetailsScreen(product: product),
                settings: settings,
              );
            }
            case '/add-tax-rate': {
              final args = settings.arguments as Map<String, dynamic>?;
              final taxRate = args != null ? args['taxRate'] as TaxRate? : null;
              final isEdit = args != null ? (args['isEdit'] as bool? ?? false) : false;
              return MaterialPageRoute(
                builder: (_) => AddTaxRateForm(taxRate: taxRate, isEdit: isEdit),
                settings: settings,
              );
            }
            case '/tax-details': {
              final tax = settings.arguments as TaxRate;
              return MaterialPageRoute(
                builder: (_) => TaxDetailsScreen(taxRate: tax),
                settings: settings,
              );
            }
            case '/create-invoice': {
              // Create invoice may accept optional args later
              return MaterialPageRoute(
                builder: (_) => const CreateInvoiceScreen(),
                settings: settings,
              );
            }
            case '/createInvoice': {
              final invoice = settings.arguments as Invoice?;
              return MaterialPageRoute(
                builder: (_) => CreateInvoiceScreen(invoice: invoice),
                settings: settings,
              );
            }
            case '/view-invoice': {
              final invoice = settings.arguments as Invoice;
              return MaterialPageRoute(
                builder: (_) => ViewInvoiceScreen(invoice: invoice),
                settings: settings,
              );
            }
          }
          return null;
        },
      );
    });
  }
}
