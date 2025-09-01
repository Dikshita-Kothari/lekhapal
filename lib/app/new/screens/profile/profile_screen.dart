import 'package:flutter/material.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            AppHeader(
              title: 'Profile',
              showBackButton: true,
              isDarkMode: ThemeProvider.of(context)?.isDarkMode ?? false,
              onThemeToggle: _toggleTheme,
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.spacingXl),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        // Profile Header Card
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.getCardColor(context),
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                            border: Border.all(color: AppTheme.getBorderColor(context)),
                            boxShadow: [AppTheme.getShadow(context)],
                          ),
                          padding: const EdgeInsets.all(AppTheme.spacingXxl),
                          child: Column(
                            children: [
                              // Profile Avatar
                              Container(
                                width: 100,
                                height: 100,
                                decoration: const BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text(
                                    '👤',
                                    style: TextStyle(
                                      fontSize: AppTheme.fontSizeMassive,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingXl),
                              
                              // Name
                              Text(
                                'John Smith',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeXxl,
                                  fontWeight: AppTheme.fontWeightBold,
                                  color: AppTheme.getTextColor(context),
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingSm),
                              
                              // Email
                              Text(
                                'john.smith@example.com',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeMd,
                                  color: AppTheme.getSecondaryTextColor(context),
                                ),
                              ),
                              
                              const SizedBox(height: AppTheme.spacingXxxl),
                              
                              // Profile Stats
                              Row(
                                children: [
                                  Expanded(
                                    child: _StatWidget(
                                      number: '12',
                                      label: 'Clients',
                                    ),
                                  ),
                                  Expanded(
                                    child: _StatWidget(
                                      number: '25',
                                      label: 'Invoices',
                                    ),
                                  ),
                                  Expanded(
                                    child: _StatWidget(
                                      number: '\$15K',
                                      label: 'Revenue',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacingXl),
                        
                        // Profile Details Card
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.getCardColor(context),
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                            border: Border.all(color: AppTheme.getBorderColor(context)),
                            boxShadow: [AppTheme.getShadow(context)],
                          ),
                          padding: const EdgeInsets.all(AppTheme.spacingXxl),
                          child: Column(
                            children: [
                              _DetailRow(
                                label: 'Full Name',
                                value: 'John Smith',
                              ),
                              _DetailRow(
                                label: 'Email',
                                value: 'john.smith@example.com',
                              ),
                              _DetailRow(
                                label: 'Company',
                                value: 'Smith Consulting LLC',
                              ),
                              _DetailRow(
                                label: 'Phone',
                                value: '+1 (555) 123-4567',
                              ),
                              _DetailRow(
                                label: 'Address',
                                value: '123 Main St, City, State 12345',
                              ),
                              _DetailRow(
                                label: 'Member Since',
                                value: 'January 2024',
                                showBorder: false,
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: AppTheme.spacingXl),
                        
                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                text: '✏️ Edit Profile',
                                onPressed: () {
                                  Navigator.pushNamed(context, '/editProfile');
                                },
                                gradient: AppTheme.primaryGradient,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingLg),
                            Expanded(
                              child: AppButton(
                                text: '🚪 Logout',
                                onPressed: _logout,
                                type: AppButtonType.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatWidget extends StatelessWidget {
  final String number;
  final String label;

  const _StatWidget({
    Key? key,
    required this.number,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: AppTheme.fontSizeXl,
              fontWeight: AppTheme.fontWeightBold,
              color: AppTheme.primaryStart,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Text(
            label,
            style: TextStyle(
              fontSize: AppTheme.fontSizeXs,
              color: AppTheme.getSecondaryTextColor(context),
              fontWeight: AppTheme.fontWeightMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showBorder;

  const _DetailRow({
    Key? key,
    required this.label,
    required this.value,
    this.showBorder = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: showBorder
            ? Border(
                bottom: BorderSide(
                  color: AppTheme.getBorderColor(context),
                  width: 1,
                ),
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingSm),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.getSecondaryTextColor(context),
                fontSize: AppTheme.fontSizeMd,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.getTextColor(context),
                fontSize: AppTheme.fontSizeMd,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
