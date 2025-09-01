import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/floating_action_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class TaxSettingsScreen extends StatefulWidget {
  const TaxSettingsScreen({Key? key}) : super(key: key);

  @override
  State<TaxSettingsScreen> createState() => _TaxSettingsScreenState();
}

class _TaxSettingsScreenState extends State<TaxSettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _fabController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _fabScaleAnimation;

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

  void _navigateToAddTaxRate() {
    Navigator.pushNamed(context, '/add-tax-rate');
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
                  title: 'Tax Settings',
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppTheme.spacingXl),
                      child: Column(
                        children: [
                          // Tax Rates Section
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.getCardColor(context),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                              border: Border.all(color: AppTheme.getBorderColor(context)),
                              boxShadow: [AppTheme.getShadow(context)],
                            ),
                            padding: const EdgeInsets.all(AppTheme.spacingXxl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tax Rates',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeLg,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                ),
                                
                                const SizedBox(height: AppTheme.spacingXl),
                                
                                // Tax Rate Items
                                _TaxRateItem(
                                  name: 'Goods & Services Tax (GST)',
                                  description: 'Standard rate for most goods and services',
                                  percentage: '10%',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _TaxRateItem(
                                  name: 'Service Tax',
                                  description: 'Higher rate for premium services',
                                  percentage: '18%',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _TaxRateItem(
                                  name: 'Reduced Rate',
                                  description: 'Lower rate for essential items',
                                  percentage: '5%',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingMd),
                                
                                _TaxRateItem(
                                  name: 'Tax Exempt',
                                  description: 'No tax applied',
                                  percentage: '0%',
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: AppTheme.spacingXl),
                          
                          // Tax Summary Section
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.getCardColor(context),
                              borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                              border: Border.all(color: AppTheme.getBorderColor(context)),
                              boxShadow: [AppTheme.getShadow(context)],
                            ),
                            padding: const EdgeInsets.all(AppTheme.spacingXxl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tax Summary (This Month)',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeLg,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                ),
                                
                                const SizedBox(height: AppTheme.spacingXl),
                                
                                GridView.count(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: AppTheme.spacingLg,
                                  mainAxisSpacing: AppTheme.spacingLg,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  childAspectRatio: 1.2,
                                  children: const [
                                    _TaxSummaryCard(
                                      value: '\$2,450',
                                      label: 'Total Tax Collected',
                                    ),
                                    _TaxSummaryCard(
                                      value: '\$1,850',
                                      label: 'GST Collected',
                                    ),
                                    _TaxSummaryCard(
                                      value: '\$600',
                                      label: 'Service Tax',
                                    ),
                                    _TaxSummaryCard(
                                      value: '15',
                                      label: 'Taxable Invoices',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
                onPressed: _navigateToAddTaxRate,
                icon: '+',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaxRateItem extends StatelessWidget {
  final String name;
  final String description;
  final String percentage;

  const _TaxRateItem({
    Key? key,
    required this.name,
    required this.description,
    required this.percentage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeMd,
                    fontWeight: AppTheme.fontWeightSemiBold,
                    color: AppTheme.getTextColor(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeSm,
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                ),
              ],
            ),
          ),
          Text(
            percentage,
            style: const TextStyle(
              fontSize: AppTheme.fontSizeXl,
              fontWeight: AppTheme.fontWeightBold,
              color: AppTheme.taxStart,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaxSummaryCard extends StatelessWidget {
  final String value;
  final String label;

  const _TaxSummaryCard({
    Key? key,
    required this.value,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeXxxl,
                fontWeight: AppTheme.fontWeightBold,
                color: AppTheme.taxStart,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeXs,
                color: AppTheme.getSecondaryTextColor(context),
                fontWeight: AppTheme.fontWeightMedium,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}
