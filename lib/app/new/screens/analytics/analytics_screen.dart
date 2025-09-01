import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/dashboard_card.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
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
          0.6 + index * 0.1,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            AppHeader(
              title: 'Analytics',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              onThemeToggle: _toggleTheme,
              onProfilePressed: _navigateToProfile,
              showLogout: true,
              onLogoutPressed: _logout,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                child: Column(
                  children: [
                    // KPI Overview
                    SlideTransition(
                      position: _cardAnimations[0],
                      child: GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppTheme.spacingLg,
                        mainAxisSpacing: AppTheme.spacingLg,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1.3,
                        children: [
                          _KPICard(
                            value: '\$24,580',
                            label: 'Total Revenue',
                            trend: '↗ +15.2%',
                            trendColor: AppTheme.taxStart,
                          ),
                          _KPICard(
                            value: '89%',
                            label: 'Collection Rate',
                            trend: '↗ +3.1%',
                            trendColor: AppTheme.taxStart,
                          ),
                          _KPICard(
                            value: '\$2,048',
                            label: 'Avg Invoice',
                            trend: '↘ -2.8%',
                            trendColor: AppTheme.statusOverdueText,
                          ),
                          _KPICard(
                            value: '4.2',
                            label: 'Days to Pay',
                            trend: '↗ -1.3 days',
                            trendColor: AppTheme.taxStart,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.spacingXxxl),
                    
                    // Charts Grid
                    Column(
                      children: [
                        // Monthly Revenue Trend
                        SlideTransition(
                          position: _cardAnimations[1],
                          child: _ChartCard(
                            title: 'Monthly Revenue Trend',
                            icon: '📈',
                            description: 'Revenue growth over the last 6 months',
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacingXl),
                        
                        // Invoice Status Distribution
                        SlideTransition(
                          position: _cardAnimations[2],
                          child: _ChartCard(
                            title: 'Invoice Status Distribution',
                            icon: '🥧',
                            description: 'Breakdown of paid, pending, and overdue invoices',
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacingXl),
                        
                        // Top Clients by Revenue
                        SlideTransition(
                          position: _cardAnimations[3],
                          child: _ChartCard(
                            title: 'Top Clients by Revenue',
                            icon: '📊',
                            description: 'Your highest-value clients this quarter',
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacingXl),
                        
                        // Service Performance
                        SlideTransition(
                          position: _cardAnimations[4],
                          child: _ChartCard(
                            title: 'Service Performance',
                            icon: '🎯',
                            description: 'Most popular services and items sold',
                          ),
                        ),
                      ],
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

class _KPICard extends StatelessWidget {
  final String value;
  final String label;
  final String trend;
  final Color trendColor;

  const _KPICard({
    Key? key,
    required this.value,
    required this.label,
    required this.trend,
    required this.trendColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        boxShadow: [AppTheme.getShadow(context)],
      ),
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ShaderMask(
              shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: AppTheme.fontSizeXxxl,
                  fontWeight: AppTheme.fontWeightBold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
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
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Flexible(
            child: Text(
              trend,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSm,
                color: trendColor,
                fontWeight: AppTheme.fontWeightMedium,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String icon;
  final String description;

  const _ChartCard({
    Key? key,
    required this.title,
    required this.icon,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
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
            title,
            style: TextStyle(
              fontSize: AppTheme.fontSizeLg,
              fontWeight: AppTheme.fontWeightSemiBold,
              color: AppTheme.getTextColor(context),
            ),
          ),
          
          const SizedBox(height: AppTheme.spacingXl),
          
          // Chart placeholder
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryStart.withOpacity(0.1),
                  AppTheme.primaryEnd.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            ),
            child: Center(
              child: Text(
                icon,
                style: TextStyle(
                  fontSize: AppTheme.fontSizeGigantic,
                  color: AppTheme.getSecondaryTextColor(context).withOpacity(0.5),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: AppTheme.spacingLg),
          
          Text(
            description,
            style: TextStyle(
              fontSize: AppTheme.fontSizeSm,
              color: AppTheme.getSecondaryTextColor(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
