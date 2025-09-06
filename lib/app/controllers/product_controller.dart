import 'package:get/get.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

class ProductController extends GetxController {
  final ProductRepository _repository;
  
  ProductController(this._repository);

  // Observable state
  final RxList<Product> products = <Product>[].obs;
  final RxList<Product> filteredProducts = <Product>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
    
    // Listen to search query changes
    debounce(searchQuery, (_) => _performSearch(), time: const Duration(milliseconds: 500));
  }

  // Load all products
  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final result = await _repository.getAll();
      products.value = result;
      filteredProducts.value = result;
    } catch (e) {
      error.value = 'Failed to load products: ${e.toString()}';
      Get.snackbar('Error', error.value, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // Add new product
  Future<bool> addProduct(Product product) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final id = await _repository.create(product);
      if (id > 0) {
        await loadProducts(); // Refresh list
        Get.snackbar('Success', 'Product added successfully', snackPosition: SnackPosition.BOTTOM);
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to add product: ${e.toString()}';
      Get.snackbar('Error', error.value, snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update product
  Future<bool> updateProduct(Product product) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.update(product);
      if (success) {
        await loadProducts(); // Refresh list
        Get.snackbar('Success', 'Product updated successfully', snackPosition: SnackPosition.BOTTOM);
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to update product: ${e.toString()}';
      Get.snackbar('Error', error.value, snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete product
  Future<bool> deleteProduct(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.delete(id);
      if (success) {
        await loadProducts(); // Refresh list
        Get.snackbar('Success', 'Product deleted successfully', snackPosition: SnackPosition.BOTTOM);
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to delete product: ${e.toString()}';
      Get.snackbar('Error', error.value, snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Search products
  void searchProducts(String query) {
    searchQuery.value = query;
  }

  void _performSearch() async {
    if (searchQuery.value.isEmpty) {
      filteredProducts.value = products;
      return;
    }

    try {
      final result = await _repository.search(searchQuery.value);
      filteredProducts.value = result;
    } catch (e) {
      error.value = 'Search failed: ${e.toString()}';
    }
  }

  // Get product by ID
  Future<Product?> getProductById(int id) async {
    try {
      return await _repository.getById(id);
    } catch (e) {
      error.value = 'Failed to get product: ${e.toString()}';
      return null;
    }
  }

  // Business-specific methods
  Future<List<Product>> getProductsByHsnCode(String hsnCode) async {
    try {
      return await _repository.getProductsByHsnCode(hsnCode);
    } catch (e) {
      error.value = 'Failed to get products by HSN code: ${e.toString()}';
      return [];
    }
  }

  Future<List<Product>> getProductsByTaxRate(double taxRate) async {
    try {
      return await _repository.getProductsByTaxRate(taxRate);
    } catch (e) {
      error.value = 'Failed to get products by tax rate: ${e.toString()}';
      return [];
    }
  }

  Future<List<Product>> getProductsInPriceRange(double minRate, double maxRate) async {
    try {
      return await _repository.getProductsInPriceRange(minRate, maxRate);
    } catch (e) {
      error.value = 'Failed to get products in price range: ${e.toString()}';
      return [];
    }
  }

  // Clear error
  void clearError() {
    error.value = '';
  }

  // Refresh data
  Future<void> refresh() async {
    await loadProducts();
  }
}
