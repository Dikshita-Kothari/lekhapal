import 'package:flutter/material.dart';
import 'package:lekhapal/app/new/screens/clients/client_list_screen.dart';
import 'package:lekhapal/app/new/screens/transports/transport_list_screen.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/list_item.dart';
import '../../components/floating_action_button.dart';
import '../../components/status_chip.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({Key? key}) : super(key: key);

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen>
    with TickerProviderStateMixin {
  String _searchQuery = '';
  String _selectedFilter = '';
  String _sortOrder = 'name';
  bool _isSearchFocused = false;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;

  // Sample data - replace with actual data from your backend
  final List<Map<String, dynamic>> _items = [
    {
      'id': '1',
      'name': 'Laptop Computer',
      'description': 'High-performance laptop for business use',
      'price': 50000.0,
      'unit': 'piece',
      'category': 'Electronics',
      'status': 'active',
      'createdAt': '2024-01-15',
    },
    {
      'id': '2',
      'name': 'Office Chair',
      'description': 'Ergonomic office chair with lumbar support',
      'price': 15000.0,
      'unit': 'piece',
      'category': 'Furniture',
      'status': 'active',
      'createdAt': '2024-01-20',
    },
    {
      'id': '3',
      'name': 'Wireless Mouse',
      'description': 'Bluetooth wireless mouse with precision tracking',
      'price': 2500.0,
      'unit': 'piece',
      'category': 'Electronics',
      'status': 'inactive',
      'createdAt': '2024-01-25',
    },
    {
      'id': '4',
      'name': 'Desk Lamp',
      'description': 'LED desk lamp with adjustable brightness',
      'price': 3500.0,
      'unit': 'piece',
      'category': 'Furniture',
      'status': 'active',
      'createdAt': '2024-01-30',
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

  void _navigateToAddItem() {
    Navigator.of(context).pushNamed('/add-item');
  }

  void _navigateToItemDetails(Map<String, dynamic> item) {
    Navigator.of(context).pushNamed('/item-details', arguments: item);
  }

  void _navigateToProfile() {
    Navigator.of(context).pushNamed('/profile');
  }

  void _logout() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  List<Map<String, dynamic>> get _filteredItems {
    var filtered = _items.where((item) {
      final matchesSearch = item['name']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          item['description']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          item['category']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

      final matchesFilter = _selectedFilter.isEmpty ||
          item['status'] == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();

    // Sort the results
    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'name':
          return a['name'].compareTo(b['name']);
        case 'price':
          return (b['price'] as double).compareTo(a['price'] as double);
        case 'date':
          return b['createdAt'].compareTo(a['createdAt']);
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
                  title: 'Items',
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
                            hint: 'Search items...',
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
                                                DropdownMenuItem<String>(value: 'active', child: Text('Active', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'inactive', child: Text('Inactive', overflow: TextOverflow.ellipsis)),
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
                                                DropdownMenuItem<String>(value: 'name', child: Text('Name', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'price', child: Text('Price', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'date', child: Text('Date', overflow: TextOverflow.ellipsis)),
                                                DropdownMenuItem<String>(value: 'status', child: Text('Status', overflow: TextOverflow.ellipsis)),
                                              ],
                                              onChanged: (value) {
                                                setState(() {
                                                  _sortOrder = value ?? 'name';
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
                                              DropdownMenuItem<String>(value: 'active', child: Text('Active', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'inactive', child: Text('Inactive', overflow: TextOverflow.ellipsis)),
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
                                              DropdownMenuItem<String>(value: 'name', child: Text('Name', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'price', child: Text('Price', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'date', child: Text('Date', overflow: TextOverflow.ellipsis)),
                                              DropdownMenuItem<String>(value: 'status', child: Text('Status', overflow: TextOverflow.ellipsis)),
                                            ],
                                            onChanged: (value) {
                                              setState(() {
                                                _sortOrder = value ?? 'name';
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

                // Item List
                Expanded(
                  child: _filteredItems.isEmpty
                      ? const EmptyState(
                          icon: '📦',
                          message: 'No Items Found\nAdd your first item to get started',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingLg,
                          ),
                          itemCount: _filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppTheme.spacingMd,
                              ),
                              child: ListItem(
                                title: item['name'],
                                subtitle: '₹${item['price'].toStringAsFixed(0)} • ${item['category']}',
                                trailing: StatusChip(
                                  status: item['status'],
                                ),
                                onTap: () => _navigateToItemDetails(item),
                                leading: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.warningGradient,
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.borderRadiusMedium,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.inventory_2,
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
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _isSearchFocused ? 0.0 : 1.0,
              child: ScaleTransition(
                scale: _fabScaleAnimation,
                child: AppFloatingActionButton(
                  onPressed: _navigateToAddItem,
                  icon: '+',
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 2) return;
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ClientListScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TransportListScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people_alt), label: 'Clients'),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: 'Transports'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Items'),
        ],
      ),
    );
  }
}
