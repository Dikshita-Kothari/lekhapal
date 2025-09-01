import 'package:flutter/material.dart';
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
  String _sortOrder = 'name';
  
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

    // Sort clients
    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'name':
          return a['name'].compareTo(b['name']);
        case 'email':
          return a['email'].compareTo(b['email']);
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
                  onThemeToggle: _toggleTheme,
                  onProfilePressed: _navigateToProfile,
                  showLogout: true,
                  onLogoutPressed: _logout,
                ),
                
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        // Search and Filter Section
                        Padding(
                          padding: const EdgeInsets.all(AppTheme.spacingXl),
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
                              ),
                              
                              const SizedBox(height: AppTheme.spacingLg),
                              
                              // Filter row
                              Row(
                                children: [
                                  Expanded(
                                    child: AppDropdown<String>(
                                      label: '',
                                      hint: 'All Clients',
                                      value: _selectedFilter.isEmpty ? null : _selectedFilter,
                                      items: const [
                                        DropdownMenuItem(value: '', child: Text('All Clients')),
                                        DropdownMenuItem(value: 'active', child: Text('Active')),
                                        DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedFilter = value ?? '';
                                        });
                                      },
                                    ),
                                  ),
                                  
                                  const SizedBox(width: AppTheme.spacingSm),
                                  
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                                        onTap: () {
                                          setState(() {
                                            _sortOrder = _sortOrder == 'name' ? 'email' : 'name';
                                          });
                                        },
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: AppTheme.spacingLg,
                                            vertical: AppTheme.spacingSm,
                                          ),
                                          child: Text(
                                            'Sort A-Z',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: AppTheme.fontSizeSm,
                                              fontWeight: AppTheme.fontWeightSemiBold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
            child: ScaleTransition(
              scale: _fabScaleAnimation,
              child: AppFloatingActionButton(
                onPressed: _navigateToAddClient,
                icon: '+',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
