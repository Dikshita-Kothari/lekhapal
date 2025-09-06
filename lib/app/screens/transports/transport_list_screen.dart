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

  void _navigateToAddTransport() {
    Navigator.of(context).pushNamed('/add-transport').then((_) {
      _transportController.refresh();
    });
  }

  void _navigateToTransportDetails(Transport transport) {
    Navigator.of(context).pushNamed('/transport-details', arguments: transport);
  }

  List<Transport> get _filteredTransports {
    var filtered = _transportController.filteredTransports.where((transport) {
      final matchesSearch = transport.name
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
        case 'number':
          return (a.no ?? '').compareTo(b.no ?? '');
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
                  title: 'Transports',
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
                            hint: 'Search transports...',
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                              _transportController.searchTransports(value);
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
                                            child: DropdownButtonFormField<String>(
                                              decoration: InputDecoration(
                                                labelText: 'Filter by Status',
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8.0),
                                                ),
                                              ),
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
                                            child: DropdownButtonFormField<String>(
                                              decoration: InputDecoration(
                                                labelText: 'Sort by',
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8.0),
                                                ),
                                              ),
                                              value: _sortOrder,
                                              items: const [
                                                DropdownMenuItem<String>(value: 'name', child: Text('Name')),
                                                DropdownMenuItem<String>(value: 'number', child: Text('Number')),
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
                                          DropdownButtonFormField<String>(
                                            decoration: InputDecoration(
                                              labelText: 'Filter by Status',
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8.0),
                                              ),
                                            ),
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

                                          DropdownButtonFormField<String>(
                                            decoration: InputDecoration(
                                              labelText: 'Sort by',
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8.0),
                                              ),
                                            ),
                                            value: _sortOrder,
                                            items: const [
                                              DropdownMenuItem<String>(value: 'name', child: Text('Name')),
                                              DropdownMenuItem<String>(value: 'number', child: Text('Number')),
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
                    if (_transportController.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    final filteredTransports = _filteredTransports;
                    
                    return filteredTransports.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_shipping, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'No transports found',
                                  style: TextStyle(fontSize: 18, color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            itemCount: filteredTransports.length,
                            itemBuilder: (context, index) {
                              final transport = filteredTransports[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacingMd,
                                  vertical: AppTheme.spacingSm,
                                ),
                                child: ListTile(
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryStart,
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: const Icon(
                                      Icons.local_shipping,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  title: Text(
                                    transport.name,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: transport.no != null 
                                      ? Text('🚛 Vehicle No: ${transport.no}')
                                      : const Text('No vehicle number'),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      switch (value) {
                                        case 'edit':
                                          Navigator.pushNamed(
                                            context,
                                            '/add-transport',
                                            arguments: {
                                              'transport': transport,
                                              'isEdit': true,
                                            },
                                          ).then((_) {
                                            _transportController.refresh();
                                          });
                                          break;
                                        case 'delete':
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: const Text('Delete Transport'),
                                                content: Text('Are you sure you want to delete ${transport.name}?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.of(context).pop(),
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () async {
                                                      Navigator.of(context).pop();
                                                      await _transportController.deleteTransport(transport.id!);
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
                                            '/transport-details',
                                            arguments: {'transport': transport},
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
                                    '/transport-details',
                                    arguments: {'transport': transport},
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
                  onPressed: _navigateToAddTransport,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: const Icon(Icons.add, color: Colors.white),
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
