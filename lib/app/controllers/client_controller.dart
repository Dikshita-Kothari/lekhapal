import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/client.dart';
import '../repositories/client_repository.dart';
import '../database/database_helper.dart';

class ClientController extends GetxController {
  final ClientRepository _repository;
  
  ClientController(this._repository);

  // Observable state
  final RxList<Client> clients = <Client>[].obs;
  final RxList<Client> filteredClients = <Client>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadClients();
    
    // Listen to search query changes
    debounce(searchQuery, (_) => _performSearch(), time: const Duration(milliseconds: 500));
  }

  // Load all clients
  Future<void> loadClients() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final result = await _repository.getAll();
      clients.value = result;
      filteredClients.value = result;
    } catch (e) {
      error.value = 'Failed to load clients: ${e.toString()}';
      return;
    } finally {
      isLoading.value = false;
    }
  }

  // Add new client
  Future<bool> addClient(Client client) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final id = await _repository.create(client);
      if (id > 0) {
        await loadClients(); // Refresh list
        error.value = 'Client added successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to add client: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update client
  Future<bool> updateClient(Client client) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.update(client);
      if (success) {
        await loadClients(); // Refresh list
        error.value = 'Client updated successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to update client: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete client
  Future<bool> deleteClient(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final success = await _repository.delete(id);
      if (success) {
        await loadClients(); // Refresh list
        error.value = 'Client deleted successfully';
        return true;
      }
      return false;
    } catch (e) {
      error.value = 'Failed to delete client: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Search clients
  void searchClients(String query) {
    searchQuery.value = query;
  }

  void _performSearch() async {
    if (searchQuery.value.isEmpty) {
      filteredClients.value = clients;
      return;
    }

    try {
      final result = await _repository.search(searchQuery.value);
      filteredClients.value = result;
    } catch (e) {
      error.value = 'Search failed: ${e.toString()}';
    }
  }

  // Get client by ID
  Future<Client?> getClientById(int id) async {
    try {
      return await _repository.getById(id);
    } catch (e) {
      error.value = 'Failed to get client: ${e.toString()}';
      return null;
    }
  }

  // Business-specific methods
  Future<Client?> getClientByGstNo(String gstNo) async {
    try {
      return await _repository.getClientByGstNo(gstNo);
    } catch (e) {
      error.value = 'Failed to get client by GST number: ${e.toString()}';
      return null;
    }
  }

  Future<List<Client>> getClientsByState(String state) async {
    try {
      return await _repository.getClientsByState(state);
    } catch (e) {
      error.value = 'Failed to get clients by state: ${e.toString()}';
      return [];
    }
  }

  Future<List<Client>> getClientsWithGst() async {
    try {
      return await _repository.getClientsWithGst();
    } catch (e) {
      error.value = 'Failed to get clients with GST: ${e.toString()}';
      return [];
    }
  }

  // Check if client name already exists (excluding current client in edit mode)
  bool isDuplicateName(String name, {int? excludeId}) {
    return clients.any((client) => 
        client.name.toLowerCase().trim() == name.toLowerCase().trim() && 
        client.id != excludeId);
  }

  // Check if client is used in any invoices
  Future<bool> isClientUsedInInvoices(int clientId) async {
    try {
      final db = DatabaseHelper.instance.database;
      final result = await (await db).query(
        'Invoices',
        where: 'client_id = ?',
        whereArgs: [clientId],
        limit: 1,
      );
      return result.isNotEmpty;
    } catch (e) {
      return false; // If error, allow deletion to prevent UI blocking
    }
  }

  // Enhanced delete with usage check
  Future<bool> deleteClientSafe(int id) async {
    try {
      // Check if client is used in invoices
      final isUsed = await isClientUsedInInvoices(id);
      if (isUsed) {
        error.value = 'This client is used in existing invoices and cannot be deleted.';
        return false;
      }

      // Proceed with normal deletion
      return await deleteClient(id);
    } catch (e) {
      error.value = 'Failed to delete client: ${e.toString()}';
      return false;
    }
  }

  // Clear error
  void clearError() {
    error.value = '';
  }

  // Refresh data
  Future<void> refresh() async {
    await loadClients();
  }
}
