import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/dashboard_card.dart';
import '../../theme/app_theme.dart';
import '../../controllers/theme_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<Offset>> _cardAnimations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    // Create staggered animations for cards
    _cardAnimations = List.generate(8, (index) {
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          index * 0.1,
          (index * 0.1 + 0.6).clamp(0.0, 1.0),
          curve: Curves.easeOut,
        ),
      ));
    });
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final themeController = Get.find<ThemeController>();
    themeController.toggleTheme();
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _navigateToProfile() {
    Navigator.pushNamed(context, '/profile');
  }

  void _navigateToClients() {
    Navigator.pushNamed(context, '/clients');
  }

  void _navigateToTransports() {
    Navigator.pushNamed(context, '/transports');
  }

  void _navigateToInvoices() {
    Navigator.pushNamed(context, '/invoices');
  }

  void _navigateToItems() {
    Navigator.pushNamed(context, '/items');
  }

  void _navigateToAnalytics() {
    Navigator.pushNamed(context, '/analytics');
  }

  void _navigateToTaxSettings() {
    Navigator.pushNamed(context, '/taxSettings');
  }

  void _navigateToTemplateSettings() {
    Navigator.pushNamed(context, '/templateSettings');
  }

  void _navigateToBackup() {
    Navigator.pushNamed(context, '/backup');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            AppHeader(
              title: 'Dashboard',
              isDarkMode: Get.find<ThemeController>().isDarkMode,
              showProfileMenu: true,
              onThemeToggle: _toggleTheme,
              onViewProfile: _navigateToProfile,
              onLogoutPressed: _logout,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                child: Column(
                  children: [
                    // Quick Stats
                    FadeTransition(
                      opacity: _animationController,
                      child: Column(
                        children: [
                          GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppTheme.spacingLg,
                            mainAxisSpacing: AppTheme.spacingLg,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: 1.5,
                            children: const [
                              StatCard(
                                number: '12',
                                label: 'Total Clients',
                              ),
                              StatCard(
                                number: '8',
                                label: 'Active Invoices',
                              ),
                              StatCard(
                                number: '\$2,450',
                                label: 'Monthly Revenue',
                                numberColor: AppTheme.primaryStart,
                              ),
                              StatCard(
                                number: '3',
                                label: 'Pending Payments',
                                numberColor: AppTheme.warningStart,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXxxl),
                    
                    // Dashboard Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = 2;
                        if (constraints.maxWidth > 600) {
                          crossAxisCount = 3;
                        }
                        
                        return GridView.count(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: AppTheme.spacingXl,
                          mainAxisSpacing: AppTheme.spacingXl,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            // Clients Card
                            SlideTransition(
                              position: _cardAnimations[0],
                              child: DashboardCard(
                                icon: '👥',
                                title: 'Clients',
                                subtitle: 'Manage your clients',
                                gradient: AppTheme.primaryGradient,
                                onTap: _navigateToClients,
                              ),
                            ),
                            
                            // Transport Card
                            SlideTransition(
                              position: _cardAnimations[1],
                              child: DashboardCard(
                                icon: '🚛',
                                title: 'Transport',
                                subtitle: 'Shipping details',
                                gradient: AppTheme.secondaryGradient,
                                onTap: _navigateToTransports,
                              ),
                            ),
                            
                            // Invoices Card
                            SlideTransition(
                              position: _cardAnimations[2],
                              child: DashboardCard(
                                icon: '📋',
                                title: 'Invoices',
                                subtitle: 'View all invoices',
                                gradient: AppTheme.successGradient,
                                onTap: _navigateToInvoices,
                              ),
                            ),
                            
                            // Items Card
                            SlideTransition(
                              position: _cardAnimations[3],
                              child: DashboardCard(
                                icon: '📦',
                                title: 'Items',
                                subtitle: 'Product catalog',
                                gradient: AppTheme.warningGradient,
                                onTap: _navigateToItems,
                              ),
                            ),
                            
                            // Analytics Card
                            SlideTransition(
                              position: _cardAnimations[4],
                              child: DashboardCard(
                                icon: '📊',
                                title: 'Analytics',
                                subtitle: 'Reports & insights',
                                gradient: AppTheme.primaryGradient,
                                onTap: _navigateToAnalytics,
                              ),
                            ),
                            
                            // Tax Settings Card
                            SlideTransition(
                              position: _cardAnimations[5],
                              child: DashboardCard(
                                icon: '🧾',
                                title: 'Tax Settings',
                                subtitle: 'Manage tax rates',
                                gradient: AppTheme.taxGradient,
                                onTap: _navigateToTaxSettings,
                              ),
                            ),
                            
                            // Template Settings Card
                            SlideTransition(
                              position: _cardAnimations[6],
                              child: DashboardCard(
                                icon: '🎨',
                                title: 'Templates',
                                subtitle: 'Invoice templates',
                                gradient: AppTheme.secondaryGradient,
                                onTap: _navigateToTemplateSettings,
                              ),
                            ),
                            
                            // Backup Card
                            SlideTransition(
                              position: _cardAnimations[7],
                              child: DashboardCard(
                                icon: '💻',
                                title: 'Backup',
                                subtitle: 'Backup your data',
                                gradient: AppTheme.primaryGradient,
                                onTap: _navigateToBackup,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
