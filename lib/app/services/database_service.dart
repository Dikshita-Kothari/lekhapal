import 'package:get/get.dart';
import '../database/database_helper.dart';
import '../repositories/client_repository.dart';
import '../repositories/transport_repository.dart';
import '../repositories/product_repository.dart';
import '../controllers/client_controller.dart';
import '../controllers/transport_controller.dart';
import '../controllers/product_controller.dart';

class DatabaseService extends GetxService {
  late DatabaseHelper _dbHelper;
  
  DatabaseHelper get dbHelper => _dbHelper;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeDatabase();
    _registerDependencies();
  }

  Future<void> _initializeDatabase() async {
    _dbHelper = DatabaseHelper.instance;
    // Initialize database (creates tables if they don't exist)
    await _dbHelper.database;
  }

  void _registerDependencies() {
    // Register repositories
    Get.lazyPut<ClientRepository>(() => ClientRepository());
    Get.lazyPut<TransportRepository>(() => TransportRepository());
    Get.lazyPut<ProductRepository>(() => ProductRepository());
    
    // Register controllers
    Get.lazyPut<ClientController>(() => ClientController(Get.find<ClientRepository>()));
    Get.lazyPut<TransportController>(() => TransportController(Get.find<TransportRepository>()));
    Get.lazyPut<ProductController>(() => ProductController(Get.find<ProductRepository>()));
  }

  @override
  void onClose() {
    _dbHelper.close();
    super.onClose();
  }
}
