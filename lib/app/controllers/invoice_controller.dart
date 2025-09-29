import 'package:get/get.dart';
import '../models/Invoice.dart';
import '../models/InvoiceItem.dart';
import '../models/client.dart';
import '../models/transport.dart';
import '../models/product.dart';
import '../repositories/invoice_repository.dart';
import '../repositories/client_repository.dart';
import '../repositories/transport_repository.dart';
import '../repositories/product_repository.dart';

class InvoiceController extends GetxController {
  final InvoiceRepository _invoiceRepository = InvoiceRepository();
  final ClientRepository _clientRepository = ClientRepository();
  final TransportRepository _transportRepository = TransportRepository();
  final ProductRepository _productRepository = ProductRepository();

  // Observable lists
  final RxList<Invoice> invoices = <Invoice>[].obs;
  final RxList<InvoiceItem> currentInvoiceItems = <InvoiceItem>[].obs;
  final RxList<Client> clients = <Client>[].obs;
  final RxList<Transport> transports = <Transport>[].obs;
  final RxList<Product> products = <Product>[].obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  // Current invoice being edited
  final Rx<Invoice?> currentInvoice = Rx<Invoice?>(null);

  // Form validation
  final RxBool isFormValid = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  // Load all required data
  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        loadInvoices(),
        loadClients(),
        loadTransports(),
        loadProducts(),
      ]);
    } catch (e) {
      print('Failed to load data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Load invoices
  Future<void> loadInvoices() async {
    try {
      final result = await _invoiceRepository.getAllInvoices();
      invoices.value = result;
    } catch (e) {
      print('Error loading invoices: $e');
    }
  }

  // Load clients
  Future<void> loadClients() async {
    try {
      final result = await _clientRepository.getAll();
      clients.value = result;
    } catch (e) {
      print('Error loading clients: $e');
    }
  }

  // Load transports
  Future<void> loadTransports() async {
    try {
      final result = await _transportRepository.getAll();
      transports.value = result;
    } catch (e) {
      print('Error loading transports: $e');
    }
  }

  // Load products
  Future<void> loadProducts() async {
    try {
      final result = await _productRepository.getAll();
      products.value = result;
    } catch (e) {
      print('Error loading products: $e');
    }
  }

  // Create new invoice
  Future<bool> createInvoice(Invoice invoice, List<InvoiceItem> items) async {
    if (await isDuplicateInvoiceNumber(invoice.invoiceNo)) {
      return false;
    }

    isSaving.value = true;
    try {
      final id = await _invoiceRepository.createInvoice(invoice, items);
      if (id != null) {
        await loadInvoices();
        return true;
      }
      return false;
    } catch (e) {
      print('Failed to create invoice: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Update invoice
  Future<bool> updateInvoice(Invoice invoice, List<InvoiceItem> items) async {
    if (await isDuplicateInvoiceNumber(invoice.invoiceNo, excludeId: invoice.id)) {
      return false;
    }

    isSaving.value = true;
    try {
      final success = await _invoiceRepository.updateInvoiceWithItems(invoice, items);
      if (success) {
        await loadInvoices();
        return true;
      }
      return false;
    } catch (e) {
      print('Failed to update invoice: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Delete invoice
  Future<bool> deleteInvoice(int id) async {
    try {
      final success = await _invoiceRepository.deleteInvoice(id);
      if (success) {
        await loadInvoices();
        return true;
      }
      return false;
    } catch (e) {
      print('Failed to delete invoice: $e');
      return false;
    }
  }

  // Get invoice by ID
  Future<Invoice?> getInvoiceById(int id) async {
    try {
      return await _invoiceRepository.getInvoiceById(id);
    } catch (e) {
      print('Error getting invoice: $e');
      return null;
    }
  }

  // Get invoice items
  Future<List<InvoiceItem>> getInvoiceItems(int invoiceId) async {
    try {
      return await _invoiceRepository.getInvoiceItems(invoiceId);
    } catch (e) {
      print('Error getting invoice items: $e');
      return [];
    }
  }

  // Search invoices
  Future<void> searchInvoices(String query) async {
    if (query.isEmpty) {
      await loadInvoices();
      return;
    }

    try {
      final result = await _invoiceRepository.searchInvoices(query);
      invoices.value = result;
    } catch (e) {
      print('Error searching invoices: $e');
    }
  }

  // Filter invoices by status
  Future<void> filterInvoicesByStatus(String status) async {
    try {
      final result = await _invoiceRepository.getInvoicesByStatus(status);
      invoices.value = result;
    } catch (e) {
      print('Error filtering invoices: $e');
    }
  }

  // Get invoices by client
  Future<void> getInvoicesByClient(int clientId) async {
    try {
      final result = await _invoiceRepository.getInvoicesByClientId(clientId);
      invoices.value = result;
    } catch (e) {
      print('Error getting invoices by client: $e');
    }
  }

  // Check for duplicate invoice number
  Future<bool> isDuplicateInvoiceNumber(String invoiceNo, {int? excludeId}) async {
    try {
      return await _invoiceRepository.isInvoiceNumberExists(invoiceNo, excludeId: excludeId);
    } catch (e) {
      print('Error checking duplicate invoice number: $e');
      return false;
    }
  }

  // Set current invoice for editing
  void setCurrentInvoice(Invoice? invoice) {
    currentInvoice.value = invoice;
  }

  // Add item to current invoice
  void addInvoiceItem(InvoiceItem item) {
    currentInvoiceItems.add(item);
    validateForm();
  }

  // Update invoice item
  void updateInvoiceItem(int index, InvoiceItem item) {
    if (index >= 0 && index < currentInvoiceItems.length) {
      currentInvoiceItems[index] = item;
      validateForm();
    }
  }

  // Remove invoice item
  void removeInvoiceItem(int index) {
    if (index >= 0 && index < currentInvoiceItems.length) {
      currentInvoiceItems.removeAt(index);
      validateForm();
    }
  }

  // Clear current invoice items
  void clearInvoiceItems() {
    currentInvoiceItems.clear();
    validateForm();
  }

  // Calculate total amount
  double calculateTotal() {
    return currentInvoiceItems.fold(0.0, (sum, item) => sum + item.amount);
  }

  // Calculate GST amount
  double calculateGST(double gstPercent) {
    final subtotal = calculateTotal();
    return (subtotal * gstPercent) / 100;
  }

  // Calculate grand total with GST
  double calculateGrandTotal(double gstPercent) {
    final subtotal = calculateTotal();
    final gstAmount = calculateGST(gstPercent);
    return subtotal + gstAmount;
  }

  // Validate form
  void validateForm() {
    isFormValid.value = currentInvoiceItems.isNotEmpty;
  }

  // Generate next invoice number
  String generateNextInvoiceNumber() {
    if (invoices.isEmpty) {
      return 'INV-001';
    }
    
    // Find the highest invoice number
    int maxNumber = 0;
    for (final invoice in invoices) {
      final match = RegExp(r'INV-(\d+)').firstMatch(invoice.invoiceNo);
      if (match != null) {
        final number = int.tryParse(match.group(1) ?? '0') ?? 0;
        if (number > maxNumber) {
          maxNumber = number;
        }
      }
    }
    
    return 'INV-${(maxNumber + 1).toString().padLeft(3, '0')}';
  }

  // Get invoice statistics
  Future<Map<String, dynamic>> getInvoiceStats() async {
    try {
      return await _invoiceRepository.getInvoiceStats();
    } catch (e) {
      print('Error getting invoice stats: $e');
      return {};
    }
  }

  // Refresh all data
  Future<void> refresh() async {
    await loadInitialData();
  }
}
