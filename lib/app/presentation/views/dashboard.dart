
import 'package:flutter/material.dart';
import 'package:lekhapal/app/theme/app_theme.dart';
import 'package:lekhapal/app/try_and_error/invoice_generator_components.dart';
import 'package:lekhapal/app/try_and_error/invoice_generator_app.dart';

import '../../../main.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<Dashboard> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXl),
          child: SingleChildScrollView(
            child: Column(
              children: [
                AppHeader(
                  title: 'Dashboard',
                  onThemeToggle: MyAppState().toggleTheme,
                  // isDarkMode: isDarkMode,
                ),
                const SizedBox(height: AppTheme.spacingXxxl),

                // Quick Stats
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: AppTheme.spacingLg,
                  mainAxisSpacing: AppTheme.spacingLg,
                  childAspectRatio: 2.5,
                  children: const [
                    StatCard(number: '12', label: 'Total Clients'),
                    StatCard(number: '8', label: 'Active Invoices'),
                    StatCard(number: '\$2,450', label: 'Monthly Revenue'),
                    StatCard(number: '3', label: 'Pending Payments'),
                  ],
                ),

                const SizedBox(height: AppTheme.spacingXxxl),

                // Dashboard Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: AppTheme.spacingXl,
                  mainAxisSpacing: AppTheme.spacingXl,
                  childAspectRatio: 1.2,
                  children: [
                    DashboardCard(
                      icon: '👥',
                      title: 'Clients',
                      subtitle: 'Manage your clients',
                      gradient: AppTheme.primaryGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ClientListScreen()),
                      ),
                    ),
                    DashboardCard(
                      icon: '🚛',
                      title: 'Transport',
                      subtitle: 'Shipping details',
                      gradient: AppTheme.secondaryGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TransportListScreen()),
                      ),
                    ),
                    DashboardCard(
                      icon: '📋',
                      title: 'Invoices',
                      subtitle: 'View all invoices',
                      gradient: AppTheme.successGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => InvoiceListScreen()),
                      ),
                    ),
                    DashboardCard(
                      icon: '📦',
                      title: 'Items',
                      subtitle: 'Product catalog',
                      gradient: AppTheme.warningGradient,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ItemListScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}