import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/services/database_service.dart';
import 'app/invoice_app.dart';
import 'app/screens/splash_screen.dart';
import 'app/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database service
  Get.put(DatabaseService());
  await Get.find<DatabaseService>().onInit();
  
  runApp(const InvoiceApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Lekhapal - Invoice Generator',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
