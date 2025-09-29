import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../components/app_dropdown.dart' as dropdown;
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/invoice_controller.dart';
import '../../models/Invoice.dart';
import '../../models/InvoiceItem.dart';
import '../../models/client.dart';
import '../../models/transport.dart';
import '../../models/product.dart';

class CreateInvoiceScreen extends StatefulWidget {
  final Invoice? invoice;

  const CreateInvoiceScreen({Key? key, this.invoice}) : super(key: key);

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _invoiceNumberController = TextEditingController();
  final _dateController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _notesController = TextEditingController();
  final _gstController = TextEditingController();
  
  late InvoiceController _invoiceController;
  late TabController _tabController;
  
  int? _selectedClientId;
  int? _selectedTransportId;
  String _selectedStatus = 'draft';
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _invoiceController = Get.find<InvoiceController>();
    _tabController = TabController(length: 3, vsync: this);
    _isEditing = widget.invoice != null;
    
    if (_isEditing) {
      _populateFormForEditing();
    } else {
      _generateInvoiceNumber();
      _setDefaultDates();
      _gstController.text = '18.0';
    }
  }

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _dateController.dispose();
    _dueDateController.dispose();
    _notesController.dispose();
    _gstController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _populateFormForEditing() async {
    final invoice = widget.invoice!;
    _invoiceNumberController.text = invoice.invoiceNo;
    _dateController.text = invoice.date;
    _dueDateController.text = invoice.dueDate ?? '';
    _notesController.text = invoice.notes ?? '';
    _gstController.text = invoice.gst.toString();
    _selectedClientId = invoice.clientId;
    _selectedTransportId = invoice.transportId;
    _selectedStatus = invoice.status;
    
    final items = await _invoiceController.getInvoiceItems(invoice.id!);
    _invoiceController.currentInvoiceItems.value = items;
    _invoiceController.setCurrentInvoice(invoice);
  }

  void _generateInvoiceNumber() {
    _invoiceNumberController.text = _invoiceController.generateNextInvoiceNumber();
  }

  void _setDefaultDates() {
    final now = DateTime.now();
    _dateController.text = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _AddItemDialog(
          products: _invoiceController.products,
          onItemAdded: (item) {
            _invoiceController.addInvoiceItem(item);
          },
        );
      },
    );
  }

  void _removeItem(int index) {
    _invoiceController.removeInvoiceItem(index);
  }

  void _updateItemQuantity(int index, double quantity) {
    if (quantity <= 0) return;
    
    final item = _invoiceController.currentInvoiceItems[index];
    final updatedItem = item.copyWith(
      quantity: quantity,
      amount: quantity * item.rate,
    );
    _invoiceController.updateInvoiceItem(index, updatedItem);
  }

  double _calculateSubtotal() {
    return _invoiceController.calculateTotal();
  }

  double _calculateTax() {
    final gst = double.tryParse(_gstController.text) ?? 0.0;
    return _invoiceController.calculateGST(gst);
  }

  double _calculateGrandTotal() {
    final gst = double.tryParse(_gstController.text) ?? 0.0;
    return _invoiceController.calculateGrandTotal(gst);
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      controller.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  void _createOrUpdateInvoice() async {
    if (!_formKey.currentState!.validate()) return;
    if (_invoiceController.currentInvoiceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please add at least one item to the invoice'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final gst = double.tryParse(_gstController.text) ?? 0.0;
      final total = _calculateGrandTotal();
      
      final invoice = Invoice(
        id: _isEditing ? widget.invoice!.id : null,
        invoiceNo: _invoiceNumberController.text.trim(),
        clientId: _selectedClientId!,
        transportId: _selectedTransportId,
        date: _dateController.text.trim(),
        dueDate: _dueDateController.text.trim().isEmpty ? null : _dueDateController.text.trim(),
        gst: gst,
        total: total,
        status: _selectedStatus,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdAt: _isEditing ? widget.invoice!.createdAt : DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      bool success;
      if (_isEditing) {
        success = await _invoiceController.updateInvoice(invoice, _invoiceController.currentInvoiceItems);
      } else {
        success = await _invoiceController.createInvoice(invoice, _invoiceController.currentInvoiceItems);
      }

      if (success) {
        _invoiceController.clearInvoiceItems();
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to ${_isEditing ? 'update' : 'create'} invoice: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: _isEditing ? 'Edit Invoice' : 'Create Invoice',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            // Tab Bar
            Container(
              decoration: BoxDecoration(
                color: AppTheme.getCardColor(context),
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.getBorderColor(context),
                    width: 1,
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(
                    icon: Icon(Icons.info_outline),
                    text: 'Basic Info',
                  ),
                  Tab(
                    icon: Icon(Icons.shopping_cart_outlined),
                    text: 'Items & Pricing',
                  ),
                  Tab(
                    icon: Icon(Icons.summarize_outlined),
                    text: 'Summary & Notes',
                  ),
                ],
                labelColor: AppTheme.primaryStart,
                unselectedLabelColor: AppTheme.getSecondaryTextColor(context),
                indicatorColor: AppTheme.primaryStart,
                labelStyle: const TextStyle(
                  fontSize: AppTheme.fontSizeSm,
                  fontWeight: AppTheme.fontWeightMedium,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: AppTheme.fontSizeSm,
                  fontWeight: AppTheme.fontWeightRegular,
                ),
              ),
            ),
            
            Expanded(
              child: Form(
                key: _formKey,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBasicInfoTab(),
                    _buildItemsPricingTab(),
                    _buildSummaryNotesTab(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Invoice Details'),
          const SizedBox(height: AppTheme.spacingMd),
          
          AppInput(
            controller: _invoiceNumberController,
            label: 'Invoice Number',
            hint: 'Enter invoice number',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter invoice number';
              }
              return null;
            },
          ),
          
          const SizedBox(height: AppTheme.spacingLg),
          
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _selectDate(_dateController),
                  child: AbsorbPointer(
                    child: AppInput(
                      controller: _dateController,
                      label: 'Invoice Date *',
                      hint: 'YYYY-MM-DD',
                      suffixIcon: const Icon(Icons.calendar_today),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter invoice date';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingLg),
              Expanded(
                child: GestureDetector(
                  onTap: () => _selectDate(_dueDateController),
                  child: AbsorbPointer(
                    child: AppInput(
                      controller: _dueDateController,
                      label: 'Due Date (Optional)',
                      hint: 'YYYY-MM-DD',
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spacingLg),
          
          dropdown.AppDropdown<String>(
            label: 'Status',
            value: _selectedStatus,
            items: const [
              DropdownMenuItem<String>(value: 'draft', child: Text('Draft')),
              DropdownMenuItem<String>(value: 'sent', child: Text('Sent')),
              DropdownMenuItem<String>(value: 'paid', child: Text('Paid')),
              DropdownMenuItem<String>(value: 'cancelled', child: Text('Cancelled')),
            ],
            onChanged: (value) {
              setState(() {
                _selectedStatus = value ?? 'draft';
              });
            },
          ),
          
          const SizedBox(height: AppTheme.spacingXl),
          
          // HORIZONTAL SEPARATOR
          Container(
            height: 1,
            color: AppTheme.getBorderColor(context),
            margin: const EdgeInsets.symmetric(vertical: AppTheme.spacingLg),
          ),
          
          _buildSectionHeader('Client & Transport'),
          const SizedBox(height: AppTheme.spacingMd),
          
          Obx(() => dropdown.AppDropdown<int>(
            label: 'Client *',
            value: _selectedClientId,
            items: _invoiceController.clients.map((client) => DropdownMenuItem<int>(
              value: client.id,
              child: Text(client.name),
            )).toList(),
            onChanged: (value) {
              setState(() {
                _selectedClientId = value;
              });
            },
            validator: (value) {
              if (value == null) {
                return 'Please select a client';
              }
              return null;
            },
          )),
          
          const SizedBox(height: AppTheme.spacingLg),
          
          Obx(() => dropdown.AppDropdown<int>(
            label: 'Transport (Optional)',
            value: _selectedTransportId,
            items: [
              const DropdownMenuItem<int>(
                value: null,
                child: Text('No Transport'),
              ),
              ..._invoiceController.transports.map((transport) => DropdownMenuItem<int>(
                value: transport.id,
                child: Text(transport.name),
              )).toList(),
            ],
            onChanged: (value) {
              setState(() {
                _selectedTransportId = value;
              });
            },
          )),
          
          const SizedBox(height: AppTheme.spacingXl),
          
          // HORIZONTAL SEPARATOR
          Container(
            height: 1,
            color: AppTheme.getBorderColor(context),
            margin: const EdgeInsets.symmetric(vertical: AppTheme.spacingLg),
          ),
          
          _buildSectionHeader('Tax Configuration'),
          const SizedBox(height: AppTheme.spacingMd),
          
          AppInput(
            controller: _gstController,
            label: 'GST Rate (%)',
            hint: 'Enter GST percentage',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter GST rate';
              }
              final gst = double.tryParse(value);
              if (gst == null || gst < 0 || gst > 100) {
                return 'Please enter valid GST rate (0-100)';
              }
              return null;
            },
          ),
          
          const SizedBox(height: AppTheme.spacingXl),
          
          // Next Tab Button
          AppButton(
            text: 'Next: Add Items',
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _tabController.animateTo(1);
              }
            },
            gradient: AppTheme.primaryGradient,
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsPricingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Invoice Items'),
          const SizedBox(height: AppTheme.spacingLg),
          
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              color: AppTheme.getCardColor(context),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(color: AppTheme.getBorderColor(context)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() => Text(
                      'Items (${_invoiceController.currentInvoiceItems.length})',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeMd,
                        fontWeight: AppTheme.fontWeightSemiBold,
                        color: AppTheme.getTextColor(context),
                      ),
                    )),
                    AppButton(
                      text: 'Add Item',
                      onPressed: _addItem,
                      gradient: AppTheme.primaryGradient,
                      height: AppTheme.buttonHeightSmall,
                      fullWidth: false,
                    ),
                  ],
                ),
                
                Obx(() {
                  if (_invoiceController.currentInvoiceItems.isEmpty) {
                    return Column(
                      children: [
                        const SizedBox(height: AppTheme.spacingLg),
                        Text(
                          'No items added yet. Click "Add Item" to get started.',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeSm,
                            color: AppTheme.getSecondaryTextColor(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        const SizedBox(height: AppTheme.spacingLg),
                        ..._invoiceController.currentInvoiceItems.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          return _buildInvoiceItem(item, index);
                        }).toList(),
                      ],
                    );
                  }
                }),
              ],
            ),
          ),
          
          const SizedBox(height: AppTheme.spacingXl),
          
          // Navigation Buttons
          Row(
            children: [
              Expanded(
                child: AppSecondaryButton(
                  text: 'Previous',
                  onPressed: () => _tabController.animateTo(0),
                  fullWidth: true,
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: AppButton(
                  text: 'Next: Review',
                  onPressed: () {
                    if (_invoiceController.currentInvoiceItems.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Please add at least one item to continue'),
                          backgroundColor: Theme.of(context).colorScheme.error,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    _tabController.animateTo(2);
                  },
                  gradient: AppTheme.primaryGradient,
                  fullWidth: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryNotesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Invoice Summary'),
          const SizedBox(height: AppTheme.spacingLg),
          
          Obx(() => Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              color: AppTheme.getCardColor(context),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(color: AppTheme.getBorderColor(context)),
            ),
            child: Column(
              children: [
                _buildSummaryRow('Subtotal', '₹${_calculateSubtotal().toStringAsFixed(2)}'),
                _buildSummaryRow('GST (${_gstController.text}%)', '₹${_calculateTax().toStringAsFixed(2)}'),
                const Divider(),
                _buildSummaryRow('Total', '₹${_calculateGrandTotal().toStringAsFixed(2)}', isTotal: true),
              ],
            ),
          )),
          
          const SizedBox(height: AppTheme.spacingXl),
          
          // HORIZONTAL SEPARATOR
          Container(
            height: 1,
            color: AppTheme.getBorderColor(context),
            margin: const EdgeInsets.symmetric(vertical: AppTheme.spacingLg),
          ),
          
          _buildSectionHeader('Additional Information'),
          const SizedBox(height: AppTheme.spacingMd),
          
          AppInput(
            controller: _notesController,
            label: 'Notes (Optional)',
            hint: 'Enter any additional notes',
            maxLines: 3,
          ),
          
          const SizedBox(height: AppTheme.spacingXxl),
          
          // Navigation and Create Buttons
          Row(
            children: [
              Expanded(
                child: AppSecondaryButton(
                  text: 'Previous',
                  onPressed: () => _tabController.animateTo(1),
                  fullWidth: true,
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                flex: 2,
                child: Obx(() => AppButton(
                  text: _isEditing ? 'Update Invoice' : 'Create Invoice',
                  onPressed: (_isLoading || _invoiceController.isSaving.value) ? null : _createOrUpdateInvoice,
                  isLoading: _isLoading || _invoiceController.isSaving.value,
                  gradient: AppTheme.primaryGradient,
                  fullWidth: true,
                )),
              ),
            ],
          ),
          
          const SizedBox(height: AppTheme.spacingXl),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: AppTheme.fontSizeLg,
        fontWeight: AppTheme.fontWeightSemiBold,
        color: AppTheme.getTextColor(context),
      ),
    );
  }

  Widget _buildInvoiceItem(InvoiceItem item, int index) {
    final quantityController = TextEditingController(text: item.quantity.toString());
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
        border: Border.all(color: AppTheme.getBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName,
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeMd,
                        fontWeight: AppTheme.fontWeightSemiBold,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    Text(
                      item.productId != null ? 'Product Item' : 'Custom Item',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSm,
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _removeItem(index),
                icon: const Icon(Icons.delete, color: Colors.red),
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppInput(
                  controller: quantityController,
                  label: 'Quantity',
                  hint: 'Enter quantity',
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final quantity = double.tryParse(value) ?? 0.0;
                    if (quantity > 0) {
                      _updateItemQuantity(index, quantity);
                    }
                  },
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rate',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSm,
                        fontWeight: AppTheme.fontWeightMedium,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingXs),
                    Text(
                      '₹${item.rate.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeMd,
                        fontWeight: AppTheme.fontWeightSemiBold,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSm,
                        fontWeight: AppTheme.fontWeightMedium,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingXs),
                    Text(
                      '₹${item.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeMd,
                        fontWeight: AppTheme.fontWeightBold,
                        color: AppTheme.primaryStart,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingXs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? AppTheme.fontSizeMd : AppTheme.fontSizeSm,
              fontWeight: isTotal ? AppTheme.fontWeightSemiBold : AppTheme.fontWeightMedium,
              color: AppTheme.getTextColor(context),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? AppTheme.fontSizeLg : AppTheme.fontSizeMd,
              fontWeight: isTotal ? AppTheme.fontWeightBold : AppTheme.fontWeightSemiBold,
              color: isTotal ? AppTheme.primaryStart : AppTheme.getTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddItemDialog extends StatefulWidget {
  final RxList<Product> products;
  final Function(InvoiceItem) onItemAdded;

  const _AddItemDialog({
    Key? key,
    required this.products,
    required this.onItemAdded,
  }) : super(key: key);

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _customNameController = TextEditingController();
  final _customRateController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  
  int? _selectedProductId;
  bool _isCustomItem = false;

  @override
  void dispose() {
    _customNameController.dispose();
    _customRateController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Item'),
      contentPadding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 0.0),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.5,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Radio buttons in a more compact layout
              Column(
                children: [
                  RadioListTile<bool>(
                    title: const Text('Select Product', style: TextStyle(fontSize: 14)),
                    value: false,
                    groupValue: _isCustomItem,
                    onChanged: (value) {
                      setState(() {
                        _isCustomItem = value ?? false;
                        _selectedProductId = null;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                  RadioListTile<bool>(
                    title: const Text('Custom Item', style: TextStyle(fontSize: 14)),
                    value: true,
                    groupValue: _isCustomItem,
                    onChanged: (value) {
                      setState(() {
                        _isCustomItem = value ?? false;
                        _selectedProductId = null;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ],
              ),
              
              const SizedBox(height: AppTheme.spacingMd),
              
              if (!_isCustomItem) ...[
                Obx(() => dropdown.AppDropdown<int>(
                  label: 'Select Product',
                  value: _selectedProductId,
                  items: widget.products.map((product) => DropdownMenuItem<int>(
                    value: product.id,
                    child: Text('${product.name} - ₹${product.rate.toStringAsFixed(2)}'),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedProductId = value;
                    });
                  },
                )),
              ] else ...[
                AppInput(
                  controller: _customNameController,
                  label: 'Item Name',
                  hint: 'Enter custom item name',
                ),
                
                const SizedBox(height: AppTheme.spacingMd),
                
                AppInput(
                  controller: _customRateController,
                  label: 'Rate',
                  hint: 'Enter rate per unit',
                  keyboardType: TextInputType.number,
                ),
              ],
              
              const SizedBox(height: AppTheme.spacingMd),
              
              AppInput(
                controller: _quantityController,
                label: 'Quantity',
                hint: 'Enter quantity',
                keyboardType: TextInputType.number,
              ),
              
              const SizedBox(height: AppTheme.spacingMd),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        AppButton(
          text: 'Add',
          onPressed: _canAddItem() ? () {
            final quantity = double.tryParse(_quantityController.text) ?? 1.0;
            
            InvoiceItem item;
            if (_isCustomItem) {
              final rate = double.tryParse(_customRateController.text) ?? 0.0;
              item = InvoiceItem(
                invoiceId: 0,
                productId: null,
                itemName: _customNameController.text.trim(),
                quantity: quantity,
                rate: rate,
                amount: quantity * rate,
                createdAt: DateTime.now().toIso8601String(),
                updatedAt: DateTime.now().toIso8601String(),
              );
            } else {
              final product = widget.products.firstWhere((p) => p.id == _selectedProductId);
              item = InvoiceItem(
                invoiceId: 0,
                productId: product.id,
                itemName: product.name,
                quantity: quantity,
                rate: product.rate,
                amount: quantity * product.rate,
                createdAt: DateTime.now().toIso8601String(),
                updatedAt: DateTime.now().toIso8601String(),
              );
            }
            
            widget.onItemAdded(item);
            Navigator.of(context).pop();
          } : null,
          gradient: AppTheme.primaryGradient,
          fullWidth: false,
        ),
      ],
    );
  }

  bool _canAddItem() {
    if (_isCustomItem) {
      return _customNameController.text.trim().isNotEmpty &&
             _customRateController.text.trim().isNotEmpty &&
             _quantityController.text.trim().isNotEmpty &&
             (double.tryParse(_customRateController.text) ?? 0) > 0 &&
             (double.tryParse(_quantityController.text) ?? 0) > 0;
    } else {
      return _selectedProductId != null &&
             _quantityController.text.trim().isNotEmpty &&
             (double.tryParse(_quantityController.text) ?? 0) > 0;
    }
  }
}
