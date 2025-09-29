import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lekhapal/app/screens/items/item_list_screen.dart';
import 'package:lekhapal/app/screens/transports/transport_list_screen.dart';
import '../../components/app_button.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/list_item.dart';
import '../../components/floating_action_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/client_controller.dart';
import '../../models/client.dart';

class ClientListScreen extends StatefulWidget {
  const ClientListScreen({Key? key}) : super(key: key);

  @override
  State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen>
    with TickerProviderStateMixin {
  String _searchQuery = '';
  String _selectedFilter = '';
  String _sortOption = 'name_asc';
  bool _isSearchFocused = false;

  late AnimationController _animationController;
  late AnimationController _fabController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _fabScaleAnimation;
  late ClientController _clientController;

  @override
  void initState() {
    super.initState();
    _clientController = Get.find<ClientController>();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _fabScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabController,
      curve: Curves.elasticOut,
    ));

    _animationController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      _fabController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final themeProvider = ThemeProvider.of(context);
    if (themeProvider != null) {
      themeProvider.toggleTheme();
    }
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _navigateToProfile() {
    Navigator.pushNamed(context, '/profile');
  }

  void _navigateToAddClient() {
    Navigator.pushNamed(context, '/add-client').then((_) {
      _clientController.refresh();
    });
  }

  void _navigateToClientDetails(Client client) {
    Navigator.pushNamed(context, '/client-details', arguments: {'client': client});
  }

  List<Client> get _filteredClients {
    var filtered = _clientController.filteredClients.where((client) {
      final matchesSearch = _searchQuery.isEmpty ||
          client.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (client.email?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      final matchesFilter = _selectedFilter.isEmpty ||
          (_selectedFilter == 'active' && client.gstNo != null) ||
          (_selectedFilter == 'inactive' && client.gstNo == null);

      return matchesSearch && matchesFilter;
    }).toList();

    // Sort clients based on selected sort option
    filtered.sort((a, b) {
      switch (_sortOption) {
        case 'name_asc':
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case 'name_desc':
          return b.name.toLowerCase().compareTo(a.name.toLowerCase());
        case 'email_asc':
          return (a.email ?? '').toLowerCase().compareTo((b.email ?? '').toLowerCase());
        case 'email_desc':
          return (b.email ?? '').toLowerCase().compareTo((a.email ?? '').toLowerCase());
        case 'status_active_first':
          return (a.gstNo != null ? 0 : 1).compareTo(b.gstNo != null ? 0 : 1);
        case 'status_inactive_first':
          return (a.gstNo == null ? 0 : 1).compareTo(b.gstNo == null ? 0 : 1);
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
                  title: 'Clients',
                  showBackButton: true,
                  isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
                  showThemeToggle: false,
                  showProfile: false,
                  showLogout: false,
                ),

                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        // Search and Filter Section
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth > 600;
                            return Padding(
                              padding: EdgeInsets.all(
                                  isWide ? AppTheme.spacingXxl : AppTheme.spacingXl
                              ),
                              child: Column(
                                children: [
                                  // Search input
                                  AppSearchInput(
                                    hint: 'Search clients...',
                                    onChanged: (value) {
                                      setState(() {
                                        _searchQuery = value;
                                      });
                                      _clientController.searchClients(value);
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
                                          SizedBox(height: isWide ? AppTheme.spacingXl : AppTheme.spacingLg),

                                          // Filter row
                                          isWide
                                              ? Row(
                                            children: [
                                              Expanded(
                                                flex: 2,
                                                child: AppDropdown<String>(
                                                  label: 'Filter by Status',
                                                  hint: 'All Clients',
                                                  value: _selectedFilter.isEmpty ? null : _selectedFilter,
                                                  items: const [
                                                    DropdownMenuItem(value: '', child: Text('All Clients', overflow: TextOverflow.ellipsis)),
                                                    DropdownMenuItem(value: 'active', child: Text('Active', overflow: TextOverflow.ellipsis)),
                                                    DropdownMenuItem(value: 'inactive', child: Text('Inactive', overflow: TextOverflow.ellipsis)),
                                                  ],
                                                  onChanged: (value) {
                                                    setState(() {
                                                      _selectedFilter = value ?? '';
                                                    });
                                                  },
                                                ),
                                              ),

                                              SizedBox(width: isWide ? AppTheme.spacingLg : AppTheme.spacingSm),

                                              Expanded(
                                                flex: 1,
                                                child: AppDropdown<String>(
                                                  label: 'Sort by',
                                                  hint: 'Choose order',
                                                  value: _sortOption,
                                                  items: const [
                                                    DropdownMenuItem(value: 'name_asc', child: Text('Name (A–Z)', overflow: TextOverflow.ellipsis)),
                                                    DropdownMenuItem(value: 'name_desc', child: Text('Name (Z–A)', overflow: TextOverflow.ellipsis)),
                                                    DropdownMenuItem(value: 'email_asc', child: Text('Email (A–Z)', overflow: TextOverflow.ellipsis)),
                                                    DropdownMenuItem(value: 'email_desc', child: Text('Email (Z–A)', overflow: TextOverflow.ellipsis)),
                                                    DropdownMenuItem(value: 'status_active_first', child: Text('Status (Active first)', overflow: TextOverflow.ellipsis)),
                                                    DropdownMenuItem(value: 'status_inactive_first', child: Text('Status (Inactive first)', overflow: TextOverflow.ellipsis)),
                                                  ],
                                                  onChanged: (value) {
                                                    if (value == null) return;
                                                    setState(() {
                                                      _sortOption = value;
                                                    });
                                                  },
                                                ),
                                              ),
                                            ],
                                          )
                                              : Column(
                                            children: [
                                              AppDropdown<String>(
                                                label: 'Filter by Status',
                                                hint: 'All Clients',
                                                value: _selectedFilter.isEmpty ? null : _selectedFilter,
                                                items: const [
                                                  DropdownMenuItem(value: '', child: Text('All Clients', overflow: TextOverflow.ellipsis)),
                                                  DropdownMenuItem(value: 'active', child: Text('Active', overflow: TextOverflow.ellipsis)),
                                                  DropdownMenuItem(value: 'inactive', child: Text('Inactive', overflow: TextOverflow.ellipsis)),
                                                ],
                                                onChanged: (value) {
                                                  setState(() {
                                                    _selectedFilter = value ?? '';
                                                  });
                                                },
                                              ),

                                              const SizedBox(height: AppTheme.spacingLg),

                                              AppDropdown<String>(
                                                label: 'Sort by',
                                                hint: 'Choose order',
                                                value: _sortOption,
                                                items: const [
                                                  DropdownMenuItem(value: 'name_asc', child: Text('Name (A–Z)', overflow: TextOverflow.ellipsis)),
                                                  DropdownMenuItem(value: 'name_desc', child: Text('Name (Z–A)', overflow: TextOverflow.ellipsis)),
                                                  DropdownMenuItem(value: 'email_asc', child: Text('Email (A–Z)', overflow: TextOverflow.ellipsis)),
                                                  DropdownMenuItem(value: 'email_desc', child: Text('Email (Z–A)', overflow: TextOverflow.ellipsis)),
                                                  DropdownMenuItem(value: 'status_active_first', child: Text('Status (Active first)', overflow: TextOverflow.ellipsis)),
                                                  DropdownMenuItem(value: 'status_inactive_first', child: Text('Status (Inactive first)', overflow: TextOverflow.ellipsis)),
                                                ],
                                                onChanged: (value) {
                                                  if (value == null) return;
                                                  setState(() {
                                                    _sortOption = value;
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

                        // Client List
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXl),
                            child: Obx(() {
                              if (_clientController.isLoading.value) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              
                              final filteredClients = _filteredClients;
                              
                              return filteredClients.isEmpty
                                  ? const EmptyState(
                                      icon: '🔍',
                                      message: 'No clients found',
                                    )
                                  : Container(
                                      decoration: BoxDecoration(
                                        color: AppTheme.getCardColor(context),
                                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                                        border: Border.all(color: AppTheme.getBorderColor(context)),
                                        boxShadow: [AppTheme.getShadow(context)],
                                      ),
                                      child: ListView.builder(
                                        itemCount: filteredClients.length,
                                        itemBuilder: (context, index) {
                                          final client = filteredClients[index];
                                          return ListItem(
                                            title: client.name,
                                            subtitle: '${client.email ?? 'No email'} • ${client.mobileNo ?? 'No phone'}',
                                            status: client.gstNo != null ? 'active' : 'inactive',
                                            onTap: () => _navigateToClientDetails(client),
                                            showBorder: index < filteredClients.length - 1,
                                          );
                                        },
                                      ),
                                    );
                            }),
                          ),
                        ),

                        const SizedBox(height: AppTheme.spacingXl),
                      ],
                    ),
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
                  onPressed: _navigateToAddClient,
                  icon: '+',
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) return;
          if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TransportListScreen()),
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
