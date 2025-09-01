import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({Key? key}) : super(key: key);

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _invoiceNumberController = TextEditingController();
  final _clientController = TextEditingController();
  final _dateController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _notesController = TextEditingController();
  
  List<Map<String, dynamic>> _invoiceItems = [];
  String _selectedClient = '';
  String _selectedTaxRate = '10';
  bool _isLoading = false;

  // Sample data
  final List<Map<String, dynamic>> _clients = [
    {'id': '1', 'name': 'ABC Corporation', 'email': 'contact@abc.com'},
    {'id': '2', 'name': 'XYZ Industries', 'email': 'info@xyz.com'},
    {'id': '3', 'name': 'Tech Solutions Ltd', 'email': 'hello@techsol.com'},
  ];

  final List<Map<String, dynamic>> _items = [
    {'id': '1', 'name': 'Web Development', 'price': 1500.0, 'description': 'Custom website development'},
    {'id': '2', 'name': 'Mobile App', 'price': 2500.0, 'description': 'iOS and Android app development'},
    {'id': '3', 'name': 'Consulting', 'price': 100.0, 'description': 'Technical consulting per hour'},
  ];

  @override
  void initState() {
    super.initState();
    _generateInvoiceNumber();
    _setDefaultDates();
  }

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _clientController.dispose();
    _dateController.dispose();
    _dueDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _generateInvoiceNumber() {
    final now = DateTime.now();
    final invoiceNumber = 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${(now.millisecondsSinceEpoch % 1000).toString().padLeft(3, '0')}';
    _invoiceNumberController.text = invoiceNumber;
  }

  void _setDefaultDates() {
    final now = DateTime.now();
    _dateController.text = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    
    final dueDate = now.add(const Duration(days: 30));
    _dueDateController.text = '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}';
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return _AddItemDialog(
          items: _items,
          onItemAdded: (item) {
            setState(() {
              _invoiceItems.add({
                'item': item,
                'quantity': 1,
                'price': item['price'],
                'total': item['price'],
              });
            });
          },
        );
      },
    );
  }

  void _removeItem(int index) {
    setState(() {
      _invoiceItems.removeAt(index);
    });
  }

  void _updateItemQuantity(int index, int quantity) {
    if (quantity < 1) return; // Prevent negative quantities
    setState(() {
      _invoiceItems[index]['quantity'] = quantity;
      _invoiceItems[index]['total'] = _invoiceItems[index]['price'] * quantity;
    });
  }

  double _calculateSubtotal() {
    return _invoiceItems.fold(0.0, (sum, item) => sum + (item['total'] ?? 0.0));
  }

  double _calculateTax() {
    final subtotal = _calculateSubtotal();
    final taxRate = double.tryParse(_selectedTaxRate) ?? 0.0;
    return subtotal * (taxRate / 100);
  }

  double _calculateTotal() {
    return _calculateSubtotal() + _calculateTax();
  }

  void _createInvoice() async {
    if (!_formKey.currentState!.validate()) return;
    if (_invoiceItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one item to the invoice'),
          backgroundColor: AppTheme.warningStart,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoading = false;
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invoice created successfully!'),
        backgroundColor: AppTheme.successStart,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            AppHeader(
              title: 'Create Invoice',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              onThemeToggle: _toggleTheme,
              showLogout: false,
            ),
            
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Invoice Information
                      _buildSectionHeader('Invoice Information'),
                      const SizedBox(height: AppTheme.spacingLg),
                      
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
                      
                      AppDropdown<String>(
                        label: 'Client',
                        value: _selectedClient.isEmpty ? null : _selectedClient,
                        items: _clients.map((client) => DropdownMenuItem<String>(
                          value: client['id'] as String,
                          child: Text(client['name'] as String),
                        )).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedClient = value ?? '';
                            final client = _clients.firstWhere((c) => c['id'] == value);
                            _clientController.text = client['name'];
                          });
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      Row(
                        children: [
                          Expanded(
                            child: AppInput(
                              controller: _dateController,
                              label: 'Invoice Date',
                              hint: 'YYYY-MM-DD',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter invoice date';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingLg),
                          Expanded(
                            child: AppInput(
                              controller: _dueDateController,
                              label: 'Due Date',
                              hint: 'YYYY-MM-DD',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter due date';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacingLg),
                      
                      AppDropdown<String>(
                        label: 'Tax Rate',
                        value: _selectedTaxRate,
                        items: const [
                          DropdownMenuItem<String>(value: '0', child: Text('0% - Tax Exempt')),
                          DropdownMenuItem<String>(value: '5', child: Text('5% - Reduced Rate')),
                          DropdownMenuItem<String>(value: '10', child: Text('10% - Standard Rate')),
                          DropdownMenuItem<String>(value: '18', child: Text('18% - Higher Rate')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedTaxRate = value ?? '10';
                          });
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Invoice Items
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
                                Text(
                                  'Items (${_invoiceItems.length})',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeMd,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                ),
                                AppButton(
                                  text: 'Add Item',
                                  onPressed: _addItem,
                                  gradient: AppTheme.primaryGradient,
                                  height: AppTheme.buttonHeightSmall,
                                  fullWidth: false,
                                ),
                              ],
                            ),
                            
                            if (_invoiceItems.isEmpty) ...[
                              const SizedBox(height: AppTheme.spacingLg),
                              Text(
                                'No items added yet. Click "Add Item" to get started.',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeSm,
                                  color: AppTheme.getSecondaryTextColor(context),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ] else ...[
                              const SizedBox(height: AppTheme.spacingLg),
                              ..._invoiceItems.asMap().entries.map((entry) {
                                final index = entry.key;
                                final item = entry.value;
                                return _buildInvoiceItem(item, index);
                              }).toList(),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Invoice Summary
                      _buildSectionHeader('Invoice Summary'),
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
                            _buildSummaryRow('Subtotal', '₹${_calculateSubtotal().toStringAsFixed(2)}'),
                            _buildSummaryRow('Tax (${_selectedTaxRate}%)', '₹${_calculateTax().toStringAsFixed(2)}'),
                            const Divider(),
                            _buildSummaryRow('Total', '₹${_calculateTotal().toStringAsFixed(2)}', isTotal: true),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                      
                      // Notes
                      AppInput(
                        controller: _notesController,
                        label: 'Notes',
                        hint: 'Enter any additional notes',
                        maxLines: 3,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXxl),
                      
                      // Create Button
                      AppButton(
                        text: 'Create Invoice',
                        onPressed: _isLoading ? null : _createInvoice,
                        isLoading: _isLoading,
                        gradient: AppTheme.primaryGradient,
                        fullWidth: true,
                      ),
                      
                      const SizedBox(height: AppTheme.spacingXl),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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

  Widget _buildInvoiceItem(Map<String, dynamic> item, int index) {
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
                      item['item']['name'],
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeMd,
                        fontWeight: AppTheme.fontWeightSemiBold,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    Text(
                      item['item']['description'],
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
              // Quantity section - fixed width
              SizedBox(
                width: 100,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quantity',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXs,
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _updateItemQuantity(index, (item['quantity'] ?? 1) - 1),
                          icon: const Icon(Icons.remove),
                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                          padding: EdgeInsets.zero,
                          iconSize: 16,
                        ),
                        Container(
                          constraints: const BoxConstraints(minWidth: 30),
                          child: Text(
                            '${item['quantity']}',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeSm,
                              fontWeight: AppTheme.fontWeightSemiBold,
                              color: AppTheme.getTextColor(context),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _updateItemQuantity(index, (item['quantity'] ?? 1) + 1),
                          icon: const Icon(Icons.add),
                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                          padding: EdgeInsets.zero,
                          iconSize: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              // Price section - flexible
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Price',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXs,
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                    Text(
                      '₹${item['price'].toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSm,
                        fontWeight: AppTheme.fontWeightSemiBold,
                        color: AppTheme.getTextColor(context),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              // Total section - flexible
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXs,
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                    Text(
                      '₹${item['total'].toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeMd,
                        fontWeight: AppTheme.fontWeightBold,
                        color: AppTheme.primaryStart,
                      ),
                      overflow: TextOverflow.ellipsis,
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
  final List<Map<String, dynamic>> items;
  final Function(Map<String, dynamic>) onItemAdded;

  const _AddItemDialog({
    Key? key,
    required this.items,
    required this.onItemAdded,
  }) : super(key: key);

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  String _selectedItemId = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Item'),
      content: SizedBox(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppDropdown<String>(
              label: 'Select Item',
              value: _selectedItemId.isEmpty ? null : _selectedItemId,
              items: widget.items.map((item) => DropdownMenuItem<String>(
                value: item['id'] as String,
                child: Text(item['name'] as String),
              )).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedItemId = value ?? '';
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        AppButton(
          text: 'Add',
          onPressed: _selectedItemId.isEmpty ? null : () {
            final selectedItem = widget.items.firstWhere((item) => item['id'] == _selectedItemId);
            widget.onItemAdded(selectedItem);
            Navigator.of(context).pop();
          },
          gradient: AppTheme.primaryGradient,
          fullWidth: false,
        ),
      ],
    );
  }
}
