import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekhapal/app/screens/clients/client_list_screen.dart';
import 'package:lekhapal/app/screens/items/item_list_screen.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/list_item.dart';
import '../../components/floating_action_button.dart';
import '../../components/status_chip.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/transport_controller.dart';
import '../../models/transport.dart';

class TransportListScreen extends StatefulWidget {
  const TransportListScreen({Key? key}) : super(key: key);

  @override
  State<TransportListScreen> createState() => _TransportListScreenState();
}

class _TransportListScreenState extends State<TransportListScreen>
    with TickerProviderStateMixin {
  String _searchQuery = '';
  String _selectedFilter = '';
  String _sortOrder = 'name';
  bool _isSearchFocused = false;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;
  late TransportController _transportController;

  @override
  void initState() {
    super.initState();
    _transportController = Get.find<TransportController>();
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

  void _navigateToAddTransport() {
    Navigator.of(context).pushNamed('/add-transport').then((_) {
      _transportController.refresh();
    });
  }

  void _navigateToTransportDetails(Transport transport) {
    Navigator.of(context).pushNamed('/transport-details', arguments: {'transport': transport});
  }

  void _navigateToProfile() {
    Navigator.of(context).pushNamed('/profile');
  }

  void _logout() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  List<Transport> get _filteredTransports {
    var filtered = _transportController.filteredTransports.where((transport) {
      final matchesSearch = _searchQuery.isEmpty ||
          transport.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (transport.no?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      final matchesFilter = _selectedFilter.isEmpty ||
          (_selectedFilter == 'active' && transport.no != null) ||
          (_selectedFilter == 'inactive' && transport.no == null);

      return matchesSearch && matchesFilter;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'name':
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case 'number':
          return (a.no ?? '').toLowerCase().compareTo((b.no ?? '').toLowerCase());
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
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header
                AppHeader(
                  title: 'Transports',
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
                            hint: 'Search transports...',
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
                                            DropdownMenuItem<String>(value: 'number', child: Text('Number', overflow: TextOverflow.ellipsis)),
                                            DropdownMenuItem<String>(value: 'date', child: Text('Date', overflow: TextOverflow.ellipsis)),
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
                                          DropdownMenuItem<String>(value: 'number', child: Text('Number', overflow: TextOverflow.ellipsis)),
                                          DropdownMenuItem<String>(value: 'date', child: Text('Date', overflow: TextOverflow.ellipsis)),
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

                // Transport List
                Expanded(
                  child: Obx(() {
                    if (_transportController.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final filteredTransports = _filteredTransports;
                    
                    return filteredTransports.isEmpty
                        ? const EmptyState(
                            icon: '🚚',
                            message: 'No Transports Found\nAdd your first transport to get started',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacingLg,
                            ),
                            itemCount: filteredTransports.length,
                            itemBuilder: (context, index) {
                              final transport = filteredTransports[index];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppTheme.spacingMd,
                                ),
                                child: ListItem(
                                  title: transport.name,
                                  subtitle: transport.no ?? 'No vehicle number',
                                  status: transport.no != null ? 'active' : 'inactive',
                                  onTap: () => _navigateToTransportDetails(transport),
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.secondaryGradient,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.borderRadiusMedium,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.local_shipping,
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
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _isSearchFocused ? 0.0 : 1.0,
              child: ScaleTransition(
                scale: _fabScaleAnimation,
                child: AppFloatingActionButton(
                  onPressed: _navigateToAddTransport,
                  icon: '+',
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 1) return;
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ClientListScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ItemListScreen()),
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
