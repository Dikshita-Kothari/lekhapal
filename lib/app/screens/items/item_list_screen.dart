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
      final matchesSearch = _searchQuery.isEmpty ||
          product.name.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesFilter = _selectedFilter.isEmpty ||
          (_selectedFilter == 'active' && product.rate > 0) ||
          (_selectedFilter == 'inactive' && product.rate <= 0);

      return matchesSearch && matchesFilter;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'name':
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case 'price':
          return b.rate.compareTo(a.rate);
        case 'date':
          return (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now());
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
      body: Column(
        children: [
          // Header
          AppHeader(
            title: 'Items',
            additionalActions: [
              IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: _navigateToProfile,
              ),
              IconButton(
                icon: const Icon(Icons.brightness_6_outlined),
                onPressed: _toggleTheme,
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
            ],
          ),

          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Column(
              children: [
                // Search Bar
                AppInput(
                  label: 'Search items...',
                  prefixIcon: const Icon(Icons.search),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.spacingMd),

                // Filter and Sort Row
                Row(
                  children: [
                    // Filter Dropdown
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingMd,
                          vertical: AppTheme.spacingSm,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.getCardColor(context),
                          borderRadius: BorderRadius.circular(
                            AppTheme.borderRadiusMedium,
                          ),
                          border: Border.all(
                            color: AppTheme.getBorderColor(context),
                            width: 1,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            hint: Text(
                              'Filter by status',
                              style: TextStyle(
                                color: AppTheme.getSecondaryTextColor(context),
                                fontSize: 14,
                              ),
                            ),
                            value: _selectedFilter.isEmpty ? null : _selectedFilter,
                            items: const [
                              DropdownMenuItem<String>(
                                value: '',
                                child: Text('All Items'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'active',
                                child: Text('Active'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'inactive',
                                child: Text('Inactive'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedFilter = value ?? '';
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingMd),

                    // Sort Dropdown
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingMd,
                          vertical: AppTheme.spacingSm,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.getCardColor(context),
                          borderRadius: BorderRadius.circular(
                            AppTheme.borderRadiusMedium,
                          ),
                          border: Border.all(
                            color: AppTheme.getBorderColor(context),
                            width: 1,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _sortOrder,
                            items: const [
                              DropdownMenuItem<String>(value: 'name', child: Text('Name', overflow: TextOverflow.ellipsis)),
                              DropdownMenuItem<String>(value: 'price', child: Text('Price', overflow: TextOverflow.ellipsis)),
                              DropdownMenuItem<String>(value: 'date', child: Text('Date', overflow: TextOverflow.ellipsis)),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _sortOrder = value!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom Navigation
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.getCardColor(context),
                      borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => const ClientListScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                            child: Container(
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    color: AppTheme.getSecondaryTextColor(context),
                                    size: 20,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Clients',
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(context),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => const TransportListScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                            child: Container(
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.local_shipping,
                                    color: AppTheme.getSecondaryTextColor(context),
                                    size: 20,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Transports',
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(context),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Items',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),

          // Items List
          Expanded(
            child: Obx(() {
              if (_productController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
              final filteredItems = _filteredItems;
              
              return filteredItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '📦',
                            style: TextStyle(fontSize: 64),
                          ),
                          const SizedBox(height: AppTheme.spacingLg),
                          Text(
                            'No Items Found\nAdd your first item to get started',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.getSecondaryTextColor(context),
                              fontSize: 16,
                            ),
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
                        final product = filteredItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTheme.spacingMd,
                          ),
                          child: ListItem(
                            title: product.name,
                            subtitle: '₹${product.rate.toStringAsFixed(2)}',
                            trailing: StatusChip(
                              status: product.rate > 0 ? 'active' : 'inactive',
                            ),
                            onTap: () => _navigateToItemDetails(product),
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
                    );
            }),
          ),
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabScaleAnimation,
        child: FloatingActionButton(
          onPressed: _navigateToAddItem,
          backgroundColor: AppTheme.primaryStart,
          child: const Icon(
            Icons.add,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
