import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekhapal/app/screens/clients/client_list_screen.dart';
import 'package:lekhapal/app/screens/transports/transport_list_screen.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/list_item.dart';
import '../../components/floating_action_button.dart';
import '../../components/status_chip.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/product_controller.dart';
import '../../models/product.dart';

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
  late ProductController _productController;

  @override
  void initState() {
    super.initState();
    _productController = Get.find<ProductController>();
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
    Navigator.of(context).pushNamed('/add-item').then((_) {
      _productController.refresh();
    });
  }

  void _navigateToItemDetails(Product product) {
    Navigator.of(context).pushNamed('/item-details', arguments: product);
  }

  void _navigateToProfile() {
    Navigator.of(context).pushNamed('/profile');
  }

  void _logout() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  List<Product> get _filteredItems {
    var filtered = _productController.filteredProducts.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      final matchesFilter = _selectedFilter.isEmpty ||
          _selectedFilter == 'active'; // Default since Product model doesn't have status

      return matchesSearch && matchesFilter;
    }).toList();

    // Sort the results
    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'name':
          return a.name.compareTo(b.name);
        case 'price':
          return b.rate.compareTo(a.rate);
        case 'date':
          return (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now());
        case 'status':
          return 0; // No status field in Product model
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
                          AppInput(
                            label: 'Search',
                            hint: 'Search items...',
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                              _productController.searchProducts(value);
                            },
                            prefixIcon: const Icon(Icons.search),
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
                                            child: DropdownButtonFormField<String>(
                                              decoration: InputDecoration(
                                                labelText: 'Filter by Status',
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                                                ),
                                              ),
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
                                            child: DropdownButtonFormField<String>(
                                              decoration: InputDecoration(
                                                labelText: 'Sort by',
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                                                ),
                                              ),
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
                                          DropdownButtonFormField<String>(
                                            decoration: InputDecoration(
                                              labelText: 'Filter by Status',
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                                              ),
                                            ),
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
                                          DropdownButtonFormField<String>(
                                            decoration: InputDecoration(
                                              labelText: 'Sort by',
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                                              ),
                                            ),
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
                  child: Obx(() {
                    if (_productController.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final filteredItems = _filteredItems;
                    
                    return filteredItems.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.inventory_2, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'No products found',
                                  style: TextStyle(fontSize: 18, color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacingLg,
                            ),
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppTheme.spacingMd,
                                ),
                                child: ListTile(
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: const Icon(
                                      Icons.inventory_2,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  title: Text(
                                    item.name,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text('💰 Rate: ₹${item.rate.toStringAsFixed(2)}'),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      switch (value) {
                                        case 'edit':
                                          _navigateToAddItem();
                                          break;
                                        case 'delete':
                                          _logout();
                                          break;
                                        case 'view':
                                          _navigateToItemDetails(item);
                                          break;
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'view',
                                        child: Row(
                                          children: [
                                            Icon(Icons.visibility),
                                            SizedBox(width: 8),
                                            Text('View Details'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit),
                                            SizedBox(width: 8),
                                            Text('Edit'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete, color: Colors.red),
                                            SizedBox(width: 8),
                                            Text('Delete', style: TextStyle(color: Colors.red)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  onTap: () => _navigateToItemDetails(item),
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
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _isSearchFocused ? 0.0 : 1.0,
              child: ScaleTransition(
                scale: _fabScaleAnimation,
                child: FloatingActionButton(
                  onPressed: _navigateToAddItem,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Icon(Icons.add, color: Colors.white),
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
