import 'package:flutter/material.dart';
import 'package:lekhapal/app/new/screens/items/item_list_screen.dart';
import 'package:lekhapal/app/new/screens/transports/transport_list_screen.dart';
import '../../components/app_button.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/list_item.dart';
import '../../components/floating_action_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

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

  // Sample client data
  final List<Map<String, dynamic>> _clients = [
    {
      'name': 'ABC Corporation',
      'email': 'contact@abc.com',
      'phone': '+1 234-567-8900',
      'status': 'active',
    },
    {
      'name': 'XYZ Industries',
      'email': 'info@xyz.com',
      'phone': '+1 987-654-3210',
      'status': 'active',
    },
    {
      'name': 'Tech Solutions Ltd',
      'email': 'hello@techsol.com',
      'phone': '+1 555-123-4567',
      'status': 'inactive',
    },
  ];

  @override
  void initState() {
    super.initState();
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
    Navigator.pushNamed(context, '/add-client');
  }

  void _navigateToClientDetails(Map<String, dynamic> client) {
    Navigator.pushNamed(context, '/client-details', arguments: client);
  }

  List<Map<String, dynamic>> get _filteredClients {
    var filtered = _clients.where((client) {
      final matchesSearch = _searchQuery.isEmpty ||
          client['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          client['email'].toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesFilter = _selectedFilter.isEmpty ||
          client['status'] == _selectedFilter;
      
      return matchesSearch && matchesFilter;
    }).toList();

    // Sort clients based on selected sort option
    filtered.sort((a, b) {
      switch (_sortOption) {
        case 'name_asc':
          return a['name'].toString().toLowerCase().compareTo(b['name'].toString().toLowerCase());
        case 'name_desc':
          return b['name'].toString().toLowerCase().compareTo(a['name'].toString().toLowerCase());
        case 'email_asc':
          return a['email'].toString().toLowerCase().compareTo(b['email'].toString().toLowerCase());
        case 'email_desc':
          return b['email'].toString().toLowerCase().compareTo(a['email'].toString().toLowerCase());
        case 'status_active_first':
          // Active before inactive
          return (a['status'] == 'active' ? 0 : 1).compareTo(b['status'] == 'active' ? 0 : 1);
        case 'status_inactive_first':
          // Inactive before active
          return (a['status'] == 'inactive' ? 0 : 1).compareTo(b['status'] == 'inactive' ? 0 : 1);
        default:
          return 0;
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final filteredClients = _filteredClients;
    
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
                            child: filteredClients.isEmpty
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
                                          title: client['name'],
                                          subtitle: '${client['email']} • ${client['phone']}',
                                          status: client['status'],
                                          onTap: () => _navigateToClientDetails(client),
                                          showBorder: index < filteredClients.length - 1,
                                        );
                                      },
                                    ),
                                  ),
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
