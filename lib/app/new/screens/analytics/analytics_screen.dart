import 'package:flutter/material.dart';
import '../../components/app_header.dart';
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

    // Staggered animations; keep end <= 1.0 to avoid assertion errors.
    _cardAnimations = List.generate(8, (index) {
      final begin = index * 0.08; // 0.00, 0.08, 0.16, ...
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(begin.clamp(0.0, 1.0), 1.0, curve: Curves.easeOut),
        ),
      );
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
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;

                  return SingleChildScrollView(
                    padding: EdgeInsets.all(
                      isWide ? AppTheme.spacingXxl : AppTheme.spacingXl,
                    ),
                    child: Column(
                      children: [
                        // KPI Overview
                        SlideTransition(
                          position: _cardAnimations[0],
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth > 600;
                              final isTall = constraints.maxHeight > 400;

                                                             return GridView.count(
                                 crossAxisCount: isWide ? 2 : 2,
                                 crossAxisSpacing: isWide
                                     ? AppTheme.spacingXl
                                     : AppTheme.spacingLg,
                                 mainAxisSpacing: isWide
                                     ? AppTheme.spacingXl
                                     : AppTheme.spacingLg,
                                 shrinkWrap: true,
                                 physics: const NeverScrollableScrollPhysics(),
                                 childAspectRatio: isTall ? 1.6 : 1.4, // More space for content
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
                                    trendColor:
                                    AppTheme.statusOverdueText,
                                  ),
                                  _KPICard(
                                    value: '4.2',
                                    label: 'Days to Pay',
                                    trend: '↗ -1.3 days',
                                    trendColor: AppTheme.taxStart,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                                                 SizedBox(height: AppTheme.spacingXxl),

                        // Charts Grid
                        Column(
                          children: [
                            // Monthly Revenue Trend
                            SlideTransition(
                              position: _cardAnimations[1],
                              child: _ChartCard(
                                title: 'Monthly Revenue Trend',
                                icon: '📈',
                                description:
                                'Revenue growth over the last 6 months',
                              ),
                            ),

                            SizedBox(height: AppTheme.spacingXl),

                            // Invoice Status Distribution
                            SlideTransition(
                              position: _cardAnimations[2],
                              child: _ChartCard(
                                title: 'Invoice Status Distribution',
                                icon: '🥧',
                                description:
                                'Breakdown of paid, pending, and overdue invoices',
                              ),
                            ),

                            SizedBox(height: AppTheme.spacingXl),

                            // Top Clients by Revenue
                            SlideTransition(
                              position: _cardAnimations[3],
                              child: _ChartCard(
                                title: 'Top Clients by Revenue',
                                icon: '📊',
                                description:
                                'Your highest-value clients this quarter',
                              ),
                            ),

                            SizedBox(height: AppTheme.spacingXl),

                            // Service Performance
                            SlideTransition(
                              position: _cardAnimations[4],
                              child: _ChartCard(
                                title: 'Service Performance',
                                icon: '🎯',
                                description:
                                'Most popular services and items sold',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 300;
        final isTall = constraints.maxHeight > 200;
        
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            border: Border.all(color: AppTheme.getBorderColor(context)),
            boxShadow: [AppTheme.getShadow(context)],
          ),
          padding: EdgeInsets.all(
            isWide ? AppTheme.spacingXl : AppTheme.spacingLg
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Value with flexible sizing
              Flexible(
                child: ShaderMask(
                  shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: isWide 
                        ? (isTall ? AppTheme.fontSizeXxl : AppTheme.fontSizeXl)
                        : (isTall ? AppTheme.fontSizeXl : AppTheme.fontSizeLg),
                      fontWeight: AppTheme.fontWeightBold,
                      color: Colors.white,
                      height: 1.0, // Tighter line height to prevent overlap
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
              
              // Proper spacing between value and label
              SizedBox(height: isTall ? AppTheme.spacingMd : AppTheme.spacingSm),
              
              // Label with flexible sizing
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isWide 
                      ? (isTall ? AppTheme.fontSizeSm : AppTheme.fontSizeXs)
                      : AppTheme.fontSizeXs,
                    color: AppTheme.getSecondaryTextColor(context),
                    fontWeight: AppTheme.fontWeightMedium,
                    letterSpacing: 0.3,
                    height: 1.2, // Proper line height
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              
              // Proper spacing between label and trend
              SizedBox(height: isTall ? AppTheme.spacingMd : AppTheme.spacingSm),
              
              // Trend with flexible sizing
              Flexible(
                child: Text(
                  trend,
                  style: TextStyle(
                    fontSize: isWide 
                      ? (isTall ? AppTheme.fontSizeMd : AppTheme.fontSizeSm)
                      : AppTheme.fontSizeXs,
                    color: trendColor,
                    fontWeight: AppTheme.fontWeightMedium,
                    height: 1.0, // Tighter line height
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        );
      },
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 500;
        final isTall = constraints.maxHeight > 300;
        
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
            border: Border.all(color: AppTheme.getBorderColor(context)),
            boxShadow: [AppTheme.getShadow(context)],
          ),
          padding: EdgeInsets.all(
            isWide ? AppTheme.spacingXxl : AppTheme.spacingXl
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isWide 
                    ? (isTall ? AppTheme.fontSizeXl : AppTheme.fontSizeLg)
                    : AppTheme.fontSizeLg,
                  fontWeight: AppTheme.fontWeightSemiBold,
                  color: AppTheme.getTextColor(context),
                ),
              ),

              SizedBox(height: isTall ? AppTheme.spacingXl : AppTheme.spacingLg),

              // Chart placeholder with responsive height
              Container(
                height: isTall ? 250 : 180,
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
                      fontSize: isWide 
                        ? (isTall ? AppTheme.fontSizeGigantic : AppTheme.fontSizeXxxl)
                        : AppTheme.fontSizeXxl,
                      color: AppTheme.getSecondaryTextColor(context).withOpacity(0.5),
                    ),
                  ),
                ),
              ),

              SizedBox(height: isTall ? AppTheme.spacingLg : AppTheme.spacingMd),

              Text(
                description,
                style: TextStyle(
                  fontSize: isWide 
                    ? (isTall ? AppTheme.fontSizeMd : AppTheme.fontSizeSm)
                    : AppTheme.fontSizeSm,
                  color: AppTheme.getSecondaryTextColor(context),
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        );
      },
    );
  }
}
