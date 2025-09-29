import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/profile_controller.dart';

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

  late final ProfileController _profileController;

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

    _profileController = Get.find<ProfileController>();
    // ensure latest data
    _profileController.loadProfile();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Get.find<ThemeController>().isDarkMode;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            AppHeader(
              title: 'Profile',
              showBackButton: true,
              isDarkMode: isDarkMode,
              showThemeToggle: false,
              showProfile: false,
            ),
            
            Expanded(
              child: Obx(() {
                if (_profileController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                final user = _profileController.currentUser.value;
                if (user == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingXl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person_off,
                              size: 64, color: AppTheme.getSecondaryTextColor(context)),
                          const SizedBox(height: AppTheme.spacingMd),
                          Text(
                            'No profile found. Please register or login.',
                            style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
                          ),
                          const SizedBox(height: AppTheme.spacingLg),
                          AppButton(
                            text: 'Go to Login',
                            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                            gradient: AppTheme.primaryGradient,
                          )
                        ],
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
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
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                  user.name.isNotEmpty ? user.name : '-',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeXl,
                                    fontWeight: AppTheme.fontWeightBold,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                ),
                                
                                const SizedBox(height: AppTheme.spacingSm),
                                
                                // Email
                                Text(
                                  user.email,
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeSm,
                                    color: AppTheme.getSecondaryTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: AppTheme.spacingXl),
                          
                          // Profile Details Card
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppTheme.getCardColor(context),
                                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                                  border: Border.all(color: AppTheme.getBorderColor(context)),
                                  boxShadow: [AppTheme.getShadow(context)],
                                ),
                                padding: EdgeInsets.all(
                                  constraints.maxWidth > 600 
                                    ? AppTheme.spacingXxl * 1.5 
                                    : AppTheme.spacingXxl
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _DetailRow(label: 'Full Name', value: user.name.isNotEmpty ? user.name : '-'),
                                    _DetailRow(label: 'Email', value: user.email),
                                    _DetailRow(label: 'Company', value: user.company ?? '-'),
                                    _DetailRow(label: 'Phone', value: user.phone ?? '-'),
                                    _DetailRow(label: 'Address', value: user.address ?? '-'),
                                    _DetailRow(label: 'City', value: user.city ?? '-'),
                                    _DetailRow(label: 'State', value: user.state ?? '-'),
                                    _DetailRow(label: 'Country', value: user.country ?? '-'),
                                    _DetailRow(label: 'ZIP', value: user.zipCode ?? '-'),
                                    _DetailRow(label: 'GST No', value: user.gstNo ?? '-'),
                                    _DetailRow(label: 'PAN No', value: user.panNo ?? '-'),
                                    _DetailRow(label: 'Website', value: user.website ?? '-', showBorder: false),
                                  ],
                                ),
                              );
                            },
                          ),
                          
                          const SizedBox(height: AppTheme.spacingXl),
                          
                          // Action Buttons
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth > 600;
                              final editBtn = AppButton(
                                text: 'Edit Profile',
                                onPressed: () => Navigator.pushNamed(context, '/editProfile')
                                    .then((_) => _profileController.loadProfile()),
                                gradient: AppTheme.primaryGradient,
                                icon: const Icon(Icons.edit, color: Colors.white, size: AppTheme.iconSizeMedium),
                              );
                              final logoutBtn = AppButton(
                                text: 'Logout',
                                onPressed: _logout,
                                type: AppButtonType.secondary,
                                icon: const Icon(Icons.logout, color: Colors.white, size: AppTheme.iconSizeMedium),
                              );
                              return isWide
                                  ? Row(children: [Expanded(child: editBtn), const SizedBox(width: AppTheme.spacingLg), Expanded(child: logoutBtn)])
                                  : Column(children: [SizedBox(width: double.infinity, child: editBtn), const SizedBox(height: AppTheme.spacingLg), SizedBox(width: double.infinity, child: logoutBtn)]);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeLg,
                fontWeight: AppTheme.fontWeightBold,
                color: AppTheme.primaryStart,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeXs,
                color: AppTheme.getSecondaryTextColor(context),
                fontWeight: AppTheme.fontWeightMedium,
              ),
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
      width: double.infinity,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(
              label,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.getSecondaryTextColor(context),
                fontSize: AppTheme.fontSizeSm,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          SizedBox(
            width: double.infinity,
            child: Text(
              value,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.getTextColor(context),
                fontSize: AppTheme.fontSizeMd,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
