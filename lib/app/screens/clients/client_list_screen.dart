import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/floating_action_button.dart';
import '../../theme/app_theme.dart';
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
  String _sortOrder = 'name';
  bool _isSearchFocused = false;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;
  late ClientController _clientController;

  @override
  void initState() {
    super.initState();
    _clientController = Get.find<ClientController>();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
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

  void _navigateToAddClient() {
    Navigator.of(context).pushNamed('/add-client').then((_) {
      _clientController.refresh();
    });
  }

  void _navigateToClientDetails(Client client) {
    Navigator.of(context).pushNamed('/client-details', arguments: client);
  }

  List<Client> get _filteredClients {
    var filtered = _clientController.filteredClients.where((client) {
      final matchesSearch = client.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      final matchesFilter = _selectedFilter.isEmpty ||
          _selectedFilter == 'active';

      return matchesSearch && matchesFilter;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'name':
          return a.name.compareTo(b.name);
        case 'email':
          return (a.email ?? '').compareTo(b.email ?? '');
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
                AppHeader(
                  title: 'Clients',
                  showBackButton: true,
                ),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    return Padding(
                      padding: EdgeInsets.all(isWide ? 32.0 : 16.0),
                      child: Column(
                        children: [
                          AppInput(
                            label: 'Search',
                            hint: 'Search clients...',
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                              _clientController.searchClients(value);
                            },
                            prefixIcon: const Icon(Icons.search),
                          ),

                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            height: _isSearchFocused ? 0 : null,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: _isSearchFocused ? 0.0 : 1.0,
                              child: Column(
                                children: [
                                  SizedBox(height: isWide ? 24.0 : 16.0),

                                  isWide 
                                    ? Row(
                                        children: [
                                          Expanded(
                                            child: AppDropdown<String>(
                                              label: 'Filter by Status',
                                              value: _selectedFilter,
                                              items: const [
                                                DropdownMenuItem<String>(value: '', child: Text('All')),
                                                DropdownMenuItem<String>(value: 'active', child: Text('Active')),
                                                DropdownMenuItem<String>(value: 'inactive', child: Text('Inactive')),
                                              ],
                                              onChanged: (value) {
                                                setState(() {
                                                  _selectedFilter = value ?? '';
                                                });
                                              },
                                            ),
                                          ),

                                          SizedBox(width: isWide ? 16.0 : 12.0),

                                          Expanded(
                                            child: AppDropdown<String>(
                                              label: 'Sort by',
                                              value: _sortOrder,
                                              items: const [
                                                DropdownMenuItem<String>(value: 'name', child: Text('Name')),
                                                DropdownMenuItem<String>(value: 'email', child: Text('Email')),
                                                DropdownMenuItem<String>(value: 'date', child: Text('Date')),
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
                                          AppDropdown<String>(
                                            label: 'Filter by Status',
                                            value: _selectedFilter,
                                            items: const [
                                              DropdownMenuItem<String>(value: '', child: Text('All')),
                                              DropdownMenuItem<String>(value: 'active', child: Text('Active')),
                                              DropdownMenuItem<String>(value: 'inactive', child: Text('Inactive')),
                                            ],
                                            onChanged: (value) {
                                              setState(() {
                                                _selectedFilter = value ?? '';
                                              });
                                            },
                                          ),

                                          const SizedBox(height: 12.0),

                                          AppDropdown<String>(
                                            label: 'Sort by',
                                            value: _sortOrder,
                                            items: const [
                                              DropdownMenuItem<String>(value: 'name', child: Text('Name')),
                                              DropdownMenuItem<String>(value: 'email', child: Text('Email')),
                                              DropdownMenuItem<String>(value: 'date', child: Text('Date')),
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

                Expanded(
                  child: Obx(() {
                    if (_clientController.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final filteredClients = _filteredClients;
                    
                    return filteredClients.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.people_outline, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'No clients found',
                                  style: TextStyle(fontSize: 18, color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            itemCount: filteredClients.length,
                            itemBuilder: (context, index) {
                              final client = filteredClients[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacingMd,
                                  vertical: AppTheme.spacingSm,
                                ),
                                child: ListTile(
                                  title: Text(
                                    client.name,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (client.email != null)
                                        Text('📧 ${client.email}'),
                                      if (client.mobileNo != null)
                                        Text('📱 ${client.mobileNo}'),
                                      if (client.gstNo != null)
                                        Text('🏢 GST: ${client.gstNo}'),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      switch (value) {
                                        case 'edit':
                                          Navigator.pushNamed(
                                            context,
                                            '/add-client',
                                            arguments: {
                                              'client': client,
                                              'isEdit': true,
                                            },
                                          ).then((_) {
                                            _clientController.refresh();
                                          });
                                          break;
                                        case 'delete':
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: const Text('Delete Client'),
                                                content: Text('Are you sure you want to delete ${client.name}?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.of(context).pop(),
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () async {
                                                      Navigator.of(context).pop();
                                                      await _clientController.deleteClient(client.id!);
                                                    },
                                                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                                                    child: const Text('Delete'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                          break;
                                        case 'view':
                                          Navigator.pushNamed(
                                            context,
                                            '/client-details',
                                            arguments: {'client': client},
                                          );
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
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    '/client-details',
                                    arguments: {'client': client},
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

          Positioned(
            bottom: 16.0,
            right: 16.0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: _isSearchFocused ? 0.0 : 1.0,
              child: ScaleTransition(
                scale: _fabScaleAnimation,
                child: FloatingActionButton(
                  onPressed: _navigateToAddClient,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
