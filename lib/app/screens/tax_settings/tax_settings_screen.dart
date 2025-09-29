import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../components/floating_action_button.dart';
import '../../components/list_item.dart';
import '../../components/status_chip.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../controllers/tax_rate_controller.dart';
import '../../models/tax_rate.dart';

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
  late final TaxRateController _taxRateController;

  String _searchQuery = '';
  String _selectedFilter = '';
  String _sortOrder = 'name';

  @override
  void initState() {
    super.initState();
    _taxRateController = Get.find<TaxRateController>();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _fabScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );

    _animationController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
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

  List<TaxRate> get _filteredTaxRates {
    var filtered = _taxRateController.filteredTaxRates.where((taxRate) {
      final matchesSearch = _searchQuery.isEmpty ||
          taxRate.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (taxRate.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      final matchesFilter = _selectedFilter.isEmpty ||
          (_selectedFilter == 'active' && taxRate.status == 'active') ||
          (_selectedFilter == 'inactive' && taxRate.status == 'inactive') ||
          (_selectedFilter == 'percentage' && taxRate.type == 'percentage') ||
          (_selectedFilter == 'fixed' && taxRate.type == 'fixed');

      return matchesSearch && matchesFilter;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOrder) {
        case 'name':
          return a.name.compareTo(b.name);
        case 'rate':
          return a.rate.compareTo(b.rate);
        case 'status':
          return a.status.compareTo(b.status);
        case 'type':
          return a.type.compareTo(b.type);
        default:
          return a.name.compareTo(b.name);
      }
    });

    return filtered;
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

  void _navigateToTaxDetails(TaxRate taxRate) {
    Navigator.pushNamed(
      context,
      '/tax-details',
      arguments: taxRate,
    );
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
                  showThemeToggle: false,
                  showProfile: false,
                  showLogout: false,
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
                                Obx(() => _filteredTaxRates.isEmpty
                                  ? Container(
                                      padding: const EdgeInsets.all(AppTheme.spacingXxl),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.receipt_long,
                                            size: 64,
                                            color: AppTheme.getSecondaryTextColor(context),
                                          ),
                                          const SizedBox(height: AppTheme.spacingLg),
                                          Text(
                                            'No Tax Rates Found',
                                            style: TextStyle(
                                              fontSize: AppTheme.fontSizeLg,
                                              fontWeight: AppTheme.fontWeightSemiBold,
                                              color: AppTheme.getTextColor(context),
                                            ),
                                          ),
                                          const SizedBox(height: AppTheme.spacingSm),
                                          Text(
                                            'Create your first tax rate to get started with invoice calculations.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: AppTheme.fontSizeMd,
                                              color: AppTheme.getSecondaryTextColor(context),
                                            ),
                                          ),
                                          const SizedBox(height: AppTheme.spacingXl),
                                          AppButton(
                                            text: 'Add Tax Rate',
                                            onPressed: _navigateToAddTaxRate,
                                            type: AppButtonType.primary,
                                            icon: const Icon(Icons.add, color: Colors.white),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Column(
                                      children: _filteredTaxRates.map((taxRate) => Column(
                                        children: [
                                          _TaxRateItem(
                                            name: taxRate.name,
                                            description: taxRate.description,
                                            percentage: '${taxRate.rate}${taxRate.type == 'percentage' ? '%' : ''}',
                                            onTap: () => _navigateToTaxDetails(taxRate),
                                          ),
                                          if (_filteredTaxRates.indexOf(taxRate) < _filteredTaxRates.length - 1)
                                            const SizedBox(height: AppTheme.spacingMd),
                                        ],
                                      )).toList(),
                                    ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: AppTheme.spacingXl),
                          
                          // Tax Summary Section
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth > 600;
                              final crossAxisCount = isWide ? 4 : 2;
                              
                              return Container(
                                decoration: BoxDecoration(
                                  color: AppTheme.getCardColor(context),
                                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                                  border: Border.all(color: AppTheme.getBorderColor(context)),
                                  boxShadow: [AppTheme.getShadow(context)],
                                ),
                                padding: EdgeInsets.all(
                                  isWide ? AppTheme.spacingXxl * 1.5 : AppTheme.spacingXxl
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tax Summary (This Month)',
                                      style: TextStyle(
                                        fontSize: isWide ? AppTheme.fontSizeXl : AppTheme.fontSizeLg,
                                        fontWeight: AppTheme.fontWeightSemiBold,
                                        color: AppTheme.getTextColor(context),
                                      ),
                                    ),
                                    
                                    SizedBox(height: isWide ? AppTheme.spacingXxl : AppTheme.spacingXl),
                                    
                                    GridView.count(
                                      crossAxisCount: crossAxisCount,
                                      crossAxisSpacing: isWide ? AppTheme.spacingXl : AppTheme.spacingLg,
                                      mainAxisSpacing: isWide ? AppTheme.spacingXl : AppTheme.spacingLg,
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      childAspectRatio: isWide ? 1.5 : 1.2,
                                      children: const [
                                        _TaxSummaryCard(
                                          value: '₹2,450',
                                          label: 'Total Tax Collected',
                                        ),
                                        _TaxSummaryCard(
                                          value: '₹1,850',
                                          label: 'GST Collected',
                                        ),
                                        _TaxSummaryCard(
                                          value: '₹600',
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
                              );
                            },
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
  final String? description;
  final String percentage;
  final VoidCallback? onTap;

  const _TaxRateItem({
    Key? key,
    required this.name,
    this.description,
    required this.percentage,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            border: Border.all(color: AppTheme.getBorderColor(context)),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            boxShadow: onTap != null ? [AppTheme.getShadow(context)] : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              child: Padding(
                padding: EdgeInsets.all(isWide ? AppTheme.spacingXl : AppTheme.spacingLg),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: isWide ? AppTheme.fontSizeLg : AppTheme.fontSizeMd,
                              fontWeight: AppTheme.fontWeightSemiBold,
                              color: AppTheme.getTextColor(context),
                            ),
                          ),
                          SizedBox(height: isWide ? AppTheme.spacingSm : 4),
                          Text(
                            description ?? '',
                            style: TextStyle(
                              fontSize: isWide ? AppTheme.fontSizeMd : AppTheme.fontSizeSm,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      percentage,
                      style: TextStyle(
                        fontSize: isWide ? AppTheme.fontSizeXxl : AppTheme.fontSizeXl,
                        fontWeight: AppTheme.fontWeightBold,
                        color: AppTheme.taxStart,
                      ),
                    ),
                    if (onTap != null) ...[
                      SizedBox(width: isWide ? AppTheme.spacingMd : AppTheme.spacingSm),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppTheme.getSecondaryTextColor(context),
                        size: isWide ? AppTheme.iconSizeMedium : AppTheme.iconSizeSmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            border: Border.all(color: AppTheme.getBorderColor(context)),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          ),
          padding: EdgeInsets.all(
            isWide ? AppTheme.spacingXxl : AppTheme.spacingXl
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: isWide ? AppTheme.fontSizeMassive : AppTheme.fontSizeXxxl,
                    fontWeight: AppTheme.fontWeightBold,
                    color: AppTheme.taxStart,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              SizedBox(height: isWide ? AppTheme.spacingSm : AppTheme.spacingXs),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isWide ? AppTheme.fontSizeSm : AppTheme.fontSizeXs,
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
      },
    );
  }
}
