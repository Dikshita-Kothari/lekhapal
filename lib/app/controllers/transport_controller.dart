import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/transport.dart';
import '../repositories/transport_repository.dart';
import '../database/database_helper.dart';

class TransportController extends GetxController {
  final TransportRepository _repository;
  
  TransportController(this._repository);

  // Observable state
  final RxList<Transport> transports = <Transport>[].obs;
  final RxList<Transport> filteredTransports = <Transport>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadTransports();
    
    // Listen to search query changes
    debounce(searchQuery, (_) => _performSearch(), time: const Duration(milliseconds: 500));
  }

  // Load all transports
  Future<void> loadTransports() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final result = await _repository.getAll();
      transports.value = result;
      filteredTransports.value = result;
    } catch (e) {
      error.value = 'Failed to load transports: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  // Add new transport
  Future<bool> addTransport(Transport transport) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final id = await _repository.create(transport);
      if (id > 0) {
        await loadTransports(); // Refresh list
        error.value = 'Transport added successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to add transport: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update transport
  Future<bool> updateTransport(Transport transport) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.update(transport);
      if (success) {
        await loadTransports(); // Refresh list
        error.value = 'Transport updated successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to update transport: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete transport
  Future<bool> deleteTransport(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.delete(id);
      if (success) {
        await loadTransports(); // Refresh list
        error.value = 'Transport deleted successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to delete transport: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Search transports
  void searchTransports(String query) {
    searchQuery.value = query;
  }

  void _performSearch() async {
    if (searchQuery.value.isEmpty) {
      filteredTransports.value = transports;
      return;
    }

    try {
      final result = await _repository.search(searchQuery.value);
      filteredTransports.value = result;
    } catch (e) {
      error.value = 'Search failed: ${e.toString()}';
    }
  }

  // Get transport by ID
  Future<Transport?> getTransportById(int id) async {
    try {
      return await _repository.getById(id);
    } catch (e) {
      error.value = 'Failed to get transport: ${e.toString()}';
      return null;
    }
  }

  // Business-specific methods
  Future<Transport?> getTransportByVehicleNo(String vehicleNo) async {
    try {
      return await _repository.getTransportByVehicleNo(vehicleNo);
    } catch (e) {
      error.value = 'Failed to get transport by vehicle number: ${e.toString()}';
      return null;
    }
  }

  Future<List<Transport>> getTransportsWithVehicles() async {
    try {
      return await _repository.getTransportsWithVehicles();
    } catch (e) {
      error.value = 'Failed to get transports with vehicles: ${e.toString()}';
      return [];
    }
  }

  // Check if transport name already exists (excluding current transport in edit mode)
  bool isDuplicateName(String name, {int? excludeId}) {
    return transports.any((transport) => 
        transport.name.toLowerCase().trim() == name.toLowerCase().trim() && 
        transport.id != excludeId);
  }

  // Check if transport is used in any invoices
  Future<bool> isTransportUsedInInvoices(int transportId) async {
    try {
      final db = DatabaseHelper.instance.database;
      final result = await (await db).query(
        'Invoices',
        where: 'transport_id = ?',
        whereArgs: [transportId],
        limit: 1,
      );
      return result.isNotEmpty;
    } catch (e) {
      return false; // If error, allow deletion to prevent UI blocking
    }
  }

  // Enhanced delete with usage check
  Future<bool> deleteTransportSafe(int id) async {
    try {
      // Check if transport is used in invoices
      final isUsed = await isTransportUsedInInvoices(id);
      if (isUsed) {
        error.value = 'This transport is used in existing invoices and cannot be deleted.';
        return false;
      }

      // Proceed with normal deletion
      return await deleteTransport(id);
    } catch (e) {
      error.value = 'Failed to delete transport: ${e.toString()}';
      return false;
    }
  }

  // Clear error
  void clearError() {
    error.value = '';
  }

  // Refresh data
  Future<void> refresh() async {
    await loadTransports();
  }
}
