import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/client_controller.dart';
import '../controllers/transport_controller.dart';
import '../controllers/product_controller.dart';
import '../controllers/invoice_controller.dart';
import '../controllers/template_controller.dart';
import '../controllers/profile_controller.dart';
import '../repositories/user_repository.dart';
import '../repositories/client_repository.dart';
import '../repositories/transport_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/invoice_repository.dart';
import '../repositories/invoice_template_repository.dart';
import '../repositories/backup_repository.dart';
import '../services/database_service.dart';
import '../services/pdf_service.dart';
import '../services/backup_service.dart';
import '../database/database_helper.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize database service first
    Get.put<DatabaseService>(DatabaseService(), permanent: true);
    
    // Initialize repositories
    Get.put<UserRepository>(UserRepository(), permanent: true);
    Get.put<ClientRepository>(ClientRepository(), permanent: true);
    Get.put<TransportRepository>(TransportRepository(), permanent: true);
    Get.put<ProductRepository>(ProductRepository(), permanent: true);
    Get.put<InvoiceRepository>(InvoiceRepository(), permanent: true);
    Get.put<InvoiceTemplateRepository>(InvoiceTemplateRepository(), permanent: true);
    Get.put<BackupRepository>(BackupRepository(), permanent: true);
    
    // Initialize services
    Get.put<PdfService>(PdfService(), permanent: true);
    Get.put<BackupService>(BackupService(), permanent: true);
    
    // Initialize controllers
    Get.put<ThemeController>(ThemeController(), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<ClientController>(ClientController(Get.find<ClientRepository>()), permanent: true);
    Get.put<TransportController>(TransportController(Get.find<TransportRepository>()), permanent: true);
    Get.put<ProductController>(ProductController(Get.find<ProductRepository>()), permanent: true);
    Get.put<InvoiceController>(InvoiceController(), permanent: true);
    Get.put<TemplateController>(TemplateController(), permanent: true);
    Get.put<ProfileController>(ProfileController(), permanent: true);
  }
}
