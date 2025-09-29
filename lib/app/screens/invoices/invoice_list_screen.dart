import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/list_item.dart';
import '../../components/floating_action_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/invoice_controller.dart';
import '../../models/Invoice.dart';
import '../../models/client.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({Key? key}) : super(key: key);

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen>
    with TickerProviderStateMixin {
  String _searchQuery = '';
  String _selectedFilter = '';
  String _sortOrder = 'date';
  bool _isSearchFocused = false;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;
  late InvoiceController _invoiceController;

  @override
  void initState() {
    super.initState();
    _invoiceController = Get.find<InvoiceController>();
    _fabAnimationController = AnimationController(
      duration: AppTheme.animationDurationMedium,
      vsync: this,
    );
    _fabScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.elasticOut,
    ));
    _fabAnimationController.forward();
    
    // Load invoices when screen initializes
    _loadInvoices();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _loadInvoices() async {
    await _invoiceController.loadInvoices();
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _navigateToCreateInvoice() async {
    final result = await Navigator.of(context).pushNamed('/createInvoice');
    if (result == true) {
      _loadInvoices(); // Refresh list after creating invoice
    }
  }

  void _navigateToInvoiceDetails(Invoice invoice) async {
    final result = await Navigator.of(context).pushNamed('/view-invoice', arguments: invoice);
    if (result == true) {
      _loadInvoices(); // Refresh list after viewing/editing invoice
    }
  }

  void _editInvoice(Invoice invoice) async {
    final result = await Navigator.of(context).pushNamed('/createInvoice', arguments: invoice);
    if (result == true) {
      _loadInvoices(); // Refresh list after editing
    }
  }

  void _deleteInvoice(Invoice invoice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Invoice'),
          content: Text('Are you sure you want to delete invoice ${invoice.invoiceNo}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final success = await _invoiceController.deleteInvoice(invoice.id!);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invoice deleted successfully'),
            backgroundColor: AppTheme.successStart,
          ),
        );
        _loadInvoices(); // Refresh list
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete invoice'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _navigateToProfile() {
    Navigator.of(context).pushNamed('/profile');
  }

  void _logout() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'paid':
        return 'Paid';
      case 'pending':
        return 'Pending';
      case 'sent':
        return 'Sent';
      case 'draft':
        return 'Draft';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'sent':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'draft':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getClientName(int? clientId) {
    if (clientId == null) return 'Unknown Client';
    final client = _invoiceController.clients.firstWhereOrNull((c) => c.id == clientId);
    return client?.name ?? 'Unknown Client';
  }

  List<Invoice> get _filteredInvoices {
    var filtered = _invoiceController.invoices.where((invoice) {
      final clientName = _getClientName(invoice.clientId);
      final matchesSearch = invoice.invoiceNo
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          clientName
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

      final matchesFilter = _selectedFilter.isEmpty ||
          invoice.status == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();

    // Sort the results
    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'date':
          return b.date.compareTo(a.date);
        case 'amount':
          return b.total.compareTo(a.total);
        case 'client':
          return _getClientName(a.clientId).compareTo(_getClientName(b.clientId));
        case 'status':
          return a.status.compareTo(b.status);
        default:
          return 0;
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header
                AppHeader(
                  title: 'Invoices',
                  showBackButton: true,
                  isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
                  showThemeToggle: false,
                  showProfile: false,
                  showLogout: false,
                ),

                // Search and Filter Section
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    return Padding(
                      padding: EdgeInsets.all(
                        isWide ? AppTheme.spacingXxl : AppTheme.spacingLg
                      ),
                      child: Column(
                        children: [
                          // Search Bar
                          AppSearchInput(
                            hint: 'Search invoices...',
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                            onFocus: () {
                              setState(() {
                                _isSearchFocused = true;
                              });
                            },
                            onUnfocus: () {
                              setState(() {
                                _isSearchFocused = false;
                              });
                            },
                          ),

                          // Filter and Sort Section (animated)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            height: _isSearchFocused ? 0 : null,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: _isSearchFocused ? 0.0 : 1.0,
                              child: Column(
                                children: [
                                  SizedBox(height: isWide ? AppTheme.spacingXl : AppTheme.spacingMd),

                                  // Filter and Sort Row
                                  isWide 
                                    ? Row(
                                        children: [
                                          // Filter Dropdown
                                          Expanded(
                                            child: AppDropdown<String>(
                                              label: 'Filter by Status',
                                              value: _selectedFilter,
                                              items: const [
                                                DropdownMenuItem<String>(value: '', child: Text('All', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'draft', child: Text('Draft', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'sent', child: Text('Sent', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'paid', child: Text('Paid', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'cancelled', child: Text('Cancelled', overflow: TextOverflow.ellipsis)),
                                              ],
                                              onChanged: (value) {
                                                setState(() {
                                                  _selectedFilter = value ?? '';
                                                });
                                              },
                                            ),
                                          ),

                                          SizedBox(width: isWide ? AppTheme.spacingLg : AppTheme.spacingMd),

                                          // Sort Dropdown
                                          Expanded(
                                            child: AppDropdown<String>(
                                              label: 'Sort by',
                                              value: _sortOrder,
                                              items: const [
                                                DropdownMenuItem<String>(value: 'date', child: Text('Date', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'amount', child: Text('Amount', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'client', child: Text('Client', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'status', child: Text('Status', overflow: TextOverflow.ellipsis)),
                                              ],
                                              onChanged: (value) {
                                                setState(() {
                                                  _sortOrder = value ?? 'date';
                                                });
                                              },
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        children: [
                                          // Filter Dropdown
                                          AppDropdown<String>(
                                            label: 'Filter by Status',
                                            value: _selectedFilter,
                                            items: const [
                                              DropdownMenuItem<String>(value: '', child: Text('All', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'draft', child: Text('Draft', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'sent', child: Text('Sent', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'paid', child: Text('Paid', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'cancelled', child: Text('Cancelled', overflow: TextOverflow.ellipsis)),
                                            ],
                                            onChanged: (value) {
                                              setState(() {
                                                _selectedFilter = value ?? '';
                                              });
                                            },
                                          ),

                                          const SizedBox(height: AppTheme.spacingMd),

                                          // Sort Dropdown
                                          AppDropdown<String>(
                                            label: 'Sort by',
                                            value: _sortOrder,
                                            items: const [
                                              DropdownMenuItem<String>(value: 'date', child: Text('Date', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'amount', child: Text('Amount', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'client', child: Text('Client', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'status', child: Text('Status', overflow: TextOverflow.ellipsis)),
                                            ],
                                            onChanged: (value) {
                                              setState(() {
                                                _sortOrder = value ?? 'date';
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // Invoice List
                Expanded(
                  child: Obx(() {
                    if (_invoiceController.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final filteredInvoices = _filteredInvoices;
                    
                    if (filteredInvoices.isEmpty) {
                      return const EmptyState(
                        icon: '📄',
                        message: 'No Invoices Found\nCreate your first invoice to get started',
                      );
                    }
                    
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingLg,
                      ),
                      itemCount: filteredInvoices.length,
                      itemBuilder: (context, index) {
                        final invoice = filteredInvoices[index];
                        final clientName = _getClientName(invoice.clientId);
                        
                        return GestureDetector(
                          onLongPress: () => _showInvoiceOptions(invoice),
                          child: ListItem(
                            title: invoice.invoiceNo,
                            subtitle: '$clientName • ₹${invoice.total.toStringAsFixed(0)}',
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spacingSm,
                                vertical: AppTheme.spacingXs,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(invoice.status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppTheme.borderRadiusSmall,
                                ),
                                border: Border.all(
                                  color: _getStatusColor(invoice.status).withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                _getStatusText(invoice.status),
                                style: TextStyle(
                                  color: _getStatusColor(invoice.status),
                                  fontSize: AppTheme.fontSizeXs,
                                  fontWeight: AppTheme.fontWeightMedium,
                                ),
                              ),
                            ),
                            onTap: () => _navigateToInvoiceDetails(invoice),
                            leading: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: AppTheme.successGradient,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.borderRadiusMedium,
                                ),
                              ),
                              child: const Icon(
                                Icons.receipt_long,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),

          // FAB
          Positioned(
            bottom: AppTheme.fabPositionBottom,
            right: AppTheme.fabPositionRight,
            child: ScaleTransition(
              scale: _fabScaleAnimation,
              child: AppFloatingActionButton(
                onPressed: _navigateToCreateInvoice,
                icon: '+',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInvoiceOptions(Invoice invoice) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.visibility),
                title: const Text('View Invoice'),
                onTap: () {
                  Navigator.pop(context);
                  _navigateToInvoiceDetails(invoice);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit Invoice'),
                onTap: () {
                  Navigator.pop(context);
                  _editInvoice(invoice);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete Invoice', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteInvoice(invoice);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
