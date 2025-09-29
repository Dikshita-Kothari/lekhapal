import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/tax_rate.dart';
import '../repositories/tax_rate_repository.dart';
import '../database/database_helper.dart';

class TaxRateController extends GetxController {
  final TaxRateRepository _repository;
  
  TaxRateController(this._repository);

  // Observable state
  final RxList<TaxRate> taxRates = <TaxRate>[].obs;
  final RxList<TaxRate> filteredTaxRates = <TaxRate>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadTaxRates();
    
    // Listen to search query changes
    debounce(searchQuery, (_) => _performSearch(), time: const Duration(milliseconds: 500));
  }

  // Load all tax rates
  Future<void> loadTaxRates() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final result = await _repository.getAll();
      taxRates.value = result;
      filteredTaxRates.value = result;
    } catch (e) {
      error.value = 'Failed to load tax rates: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  // Add new tax rate
  Future<bool> addTaxRate(TaxRate taxRate) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final id = await _repository.create(taxRate);
      if (id > 0) {
        await loadTaxRates(); // Refresh list
        error.value = 'Tax rate added successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to add tax rate: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update tax rate
  Future<bool> updateTaxRate(TaxRate taxRate) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.update(taxRate);
      if (success) {
        await loadTaxRates(); // Refresh list
        error.value = 'Tax rate updated successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to update tax rate: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete tax rate
  Future<bool> deleteTaxRate(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.delete(id);
      if (success) {
        await loadTaxRates(); // Refresh list
        error.value = 'Tax rate deleted successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to delete tax rate: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Search tax rates
  void searchTaxRates(String query) {
    searchQuery.value = query;
  }

  void _performSearch() {
    if (searchQuery.value.isEmpty) {
      filteredTaxRates.value = taxRates;
    } else {
      filteredTaxRates.value = taxRates.where((taxRate) {
        return taxRate.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
               (taxRate.description?.toLowerCase().contains(searchQuery.value.toLowerCase()) ?? false);
      }).toList();
    }
  }

  // Filter by status
  void filterByStatus(String status) {
    if (status.isEmpty || status == 'all') {
      filteredTaxRates.value = taxRates;
    } else {
      filteredTaxRates.value = taxRates.where((taxRate) => taxRate.status == status).toList();
    }
  }

  // Get active tax rates only
  Future<List<TaxRate>> getActiveTaxRates() async {
    try {
      return await _repository.getActive();
    } catch (e) {
      error.value = 'Failed to load active tax rates: ${e.toString()}';
      return [];
    }
  }

  // Refresh data
  Future<void> refresh() async {
    await loadTaxRates();
  }

  // Check if tax rate name already exists (excluding current tax rate in edit mode)
  bool isDuplicateName(String name, {int? excludeId}) {
    return taxRates.any((taxRate) => 
        taxRate.name.toLowerCase().trim() == name.toLowerCase().trim() && 
        taxRate.id != excludeId);
  }

  // Check if tax rate is used in any products or invoices
  Future<bool> isTaxRateUsedInProducts(int taxRateId) async {
    try {
      final db = DatabaseHelper.instance.database;
      final result = await (await db).query(
        'products',
        where: 'tax_percent = (SELECT rate FROM tax_rates WHERE id = ?)',
        whereArgs: [taxRateId],
        limit: 1,
      );
      return result.isNotEmpty;
    } catch (e) {
      return false; // If error, allow deletion to prevent UI blocking
    }
  }

  // Enhanced delete with usage check
  Future<bool> deleteTaxRateSafe(int id) async {
    try {
      // Check if tax rate is used in products
      final isUsed = await isTaxRateUsedInProducts(id);
      if (isUsed) {
        error.value = 'This tax rate is used in existing products and cannot be deleted.';
        return false;
      }

      // Proceed with normal deletion
      return await deleteTaxRate(id);
    } catch (e) {
      error.value = 'Failed to delete tax rate: ${e.toString()}';
      return false;
    }
  }

  // Clear error
  void clearError() {
    error.value = '';
  }

  // Get tax rate by ID
  TaxRate? getTaxRateById(int id) {
    try {
      return taxRates.firstWhere((taxRate) => taxRate.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get counts by status
  Map<String, int> getCountsByStatus() {
    Map<String, int> counts = {'active': 0, 'inactive': 0, 'total': 0};
    for (var taxRate in taxRates) {
      counts[taxRate.status] = (counts[taxRate.status] ?? 0) + 1;
      counts['total'] = (counts['total'] ?? 0) + 1;
    }
    return counts;
  }
}
