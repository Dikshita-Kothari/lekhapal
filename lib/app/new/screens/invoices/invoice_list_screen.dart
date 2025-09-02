import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/list_item.dart';
import '../../components/floating_action_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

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

  // Sample data - replace with actual data from your backend
  final List<Map<String, dynamic>> _invoices = [
    {
      'id': 'INV-001',
      'clientName': 'ABC Corporation',
      'amount': 75000.0,
      'status': 'paid',
      'date': '2024-01-15',
      'dueDate': '2024-02-15',
    },
    {
      'id': 'INV-002',
      'clientName': 'XYZ Ltd',
      'amount': 45000.0,
      'status': 'pending',
      'date': '2024-01-20',
      'dueDate': '2024-02-20',
    },
    {
      'id': 'INV-003',
      'clientName': 'Tech Solutions',
      'amount': 120000.0,
      'status': 'overdue',
      'date': '2024-01-10',
      'dueDate': '2024-02-10',
    },
    {
      'id': 'INV-004',
      'clientName': 'Global Industries',
      'amount': 85000.0,
      'status': 'paid',
      'date': '2024-01-25',
      'dueDate': '2024-02-25',
    },
  ];

  @override
  void initState() {
    super.initState();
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
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _navigateToCreateInvoice() {
    Navigator.of(context).pushNamed('/createInvoice');
  }

  void _navigateToInvoiceDetails(Map<String, dynamic> invoice) {
    Navigator.of(context).pushNamed('/view-invoice', arguments: invoice);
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
      case 'overdue':
        return 'Overdue';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> get _filteredInvoices {
    var filtered = _invoices.where((invoice) {
      final matchesSearch = invoice['id']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          invoice['clientName']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

      final matchesFilter = _selectedFilter.isEmpty ||
          invoice['status'] == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();

    // Sort the results
    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'date':
          return b['date'].compareTo(a['date']);
        case 'amount':
          return (b['amount'] as double).compareTo(a['amount'] as double);
        case 'client':
          return a['clientName'].compareTo(b['clientName']);
        case 'status':
          return a['status'].compareTo(b['status']);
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
                                              value: _selectedFilter.isEmpty ? null : _selectedFilter,
                                              items: const [
                                                DropdownMenuItem<String>(value: '', child: Text('All', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'paid', child: Text('Paid', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'pending', child: Text('Pending', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'overdue', child: Text('Overdue', overflow: TextOverflow.ellipsis)),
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
                                            value: _selectedFilter.isEmpty ? null : _selectedFilter,
                                            items: const [
                                              DropdownMenuItem<String>(value: '', child: Text('All', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'paid', child: Text('Paid', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'pending', child: Text('Pending', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'overdue', child: Text('Overdue', overflow: TextOverflow.ellipsis)),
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
                  child: _filteredInvoices.isEmpty
                      ? const EmptyState(
                          icon: '📄',
                          message: 'No Invoices Found\nCreate your first invoice to get started',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingLg,
                          ),
                          itemCount: _filteredInvoices.length,
                          itemBuilder: (context, index) {
                            final invoice = _filteredInvoices[index];
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppTheme.spacingMd,
                              ),
                              child: ListItem(
                                title: invoice['id'],
                                subtitle: '${invoice['clientName']} • ₹${invoice['amount'].toStringAsFixed(0)}',
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppTheme.spacingSm,
                                    vertical: AppTheme.spacingXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(invoice['status']).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.borderRadiusSmall,
                                    ),
                                    border: Border.all(
                                      color: _getStatusColor(invoice['status']).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    _getStatusText(invoice['status']),
                                    style: TextStyle(
                                      color: _getStatusColor(invoice['status']),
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
                        ),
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
}
