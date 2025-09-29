import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_header.dart';
import '../../components/app_input.dart';
import '../../components/app_button.dart';
import '../../theme/app_theme.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/profile_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _companyController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController();
  final _zipController = TextEditingController();
  final _gstController = TextEditingController();
  final _panController = TextEditingController();
  final _websiteController = TextEditingController();
  
  bool _isLoading = false;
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
    _prefillFromCurrentUser();
  }

  void _prefillFromCurrentUser() {
    final user = _profileController.currentUser.value;
    if (user != null) {
      _fullNameController.text = user.name;
      _emailController.text = user.email;
      _companyController.text = user.company ?? '';
      _phoneController.text = user.phone ?? '';
      _addressController.text = user.address ?? '';
      _cityController.text = user.city ?? '';
      _stateController.text = user.state ?? '';
      _countryController.text = user.country ?? '';
      _zipController.text = user.zipCode ?? '';
      _gstController.text = user.gstNo ?? '';
      _panController.text = user.panNo ?? '';
      _websiteController.text = user.website ?? '';
    } else {
      // Attempt to load then prefill when done
      _profileController.loadProfile().then((_) {
        final u = _profileController.currentUser.value;
        if (u != null && mounted) {
          setState(() {
            _fullNameController.text = u.name;
            _emailController.text = u.email;
            _companyController.text = u.company ?? '';
            _phoneController.text = u.phone ?? '';
            _addressController.text = u.address ?? '';
            _cityController.text = u.city ?? '';
            _stateController.text = u.state ?? '';
            _countryController.text = u.country ?? '';
            _zipController.text = u.zipCode ?? '';
            _gstController.text = u.gstNo ?? '';
            _panController.text = u.panNo ?? '';
            _websiteController.text = u.website ?? '';
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _zipController.dispose();
    _gstController.dispose();
    _panController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final ok = await _profileController.updateProfile(
      name: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      company: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      city: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
      state: _stateController.text.trim().isEmpty ? null : _stateController.text.trim(),
      country: _countryController.text.trim().isEmpty ? null : _countryController.text.trim(),
      zipCode: _zipController.text.trim().isEmpty ? null : _zipController.text.trim(),
      gstNo: _gstController.text.trim().isEmpty ? null : _gstController.text.trim(),
      panNo: _panController.text.trim().isEmpty ? null : _panController.text.trim(),
      website: _websiteController.text.trim().isEmpty ? null : _websiteController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: AppTheme.successStart,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to update profile'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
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
              title: 'Edit Profile',
              showBackButton: true,
              isDarkMode: isDarkMode,
              showThemeToggle: false,
              showProfile: false,
              showLogout: false,
            ),
            
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingXl),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        children: [
                          // Profile Avatar Section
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
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Change Avatar Button (placeholder)
                                AppButton(
                                  text: '📷 Change Avatar',
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Avatar change feature coming soon!'),
                                        backgroundColor: AppTheme.primaryStart,
                                      ),
                                    );
                                  },
                                  type: AppButtonType.secondary,
                                  fullWidth: false,
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: AppTheme.spacingXl),
                          
                          // Profile Information Form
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
                                  'Personal Information',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeLg,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                ),
                                
                                const SizedBox(height: AppTheme.spacingXl),
                                
                                // Full Name
                                AppInput(
                                  controller: _fullNameController,
                                  label: 'Full Name',
                                  hint: 'Enter your full name',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your full name';
                                    }
                                    return null;
                                  },
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Email
                                AppInput(
                                  controller: _emailController,
                                  label: 'Email',
                                  hint: 'Enter your email address',
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                      return 'Please enter a valid email address';
                                    }
                                    return null;
                                  },
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Company
                                AppInput(
                                  controller: _companyController,
                                  label: 'Company',
                                  hint: 'Enter your company name',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Phone
                                AppInput(
                                  controller: _phoneController,
                                  label: 'Phone Number',
                                  hint: 'Enter your phone number',
                                  keyboardType: TextInputType.phone,
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Address
                                AppInput(
                                  controller: _addressController,
                                  label: 'Address',
                                  hint: 'Enter your address',
                                  maxLines: 3,
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // City
                                AppInput(
                                  controller: _cityController,
                                  label: 'City',
                                  hint: 'Enter your city',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // State
                                AppInput(
                                  controller: _stateController,
                                  label: 'State',
                                  hint: 'Enter your state',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Country
                                AppInput(
                                  controller: _countryController,
                                  label: 'Country',
                                  hint: 'Enter your country',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // ZIP / Postal Code
                                AppInput(
                                  controller: _zipController,
                                  label: 'ZIP / Postal Code',
                                  hint: 'Enter ZIP or postal code',
                                  keyboardType: TextInputType.text,
                                ),
                                
                                const SizedBox(height: AppTheme.spacingXl),
                                
                                Text(
                                  'Business Details',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeLg,
                                    fontWeight: AppTheme.fontWeightSemiBold,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // GST No
                                AppInput(
                                  controller: _gstController,
                                  label: 'GST No',
                                  hint: 'Enter GST number',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // PAN No
                                AppInput(
                                  controller: _panController,
                                  label: 'PAN No',
                                  hint: 'Enter PAN number',
                                ),
                                
                                const SizedBox(height: AppTheme.spacingLg),
                                
                                // Website
                                AppInput(
                                  controller: _websiteController,
                                  label: 'Website',
                                  hint: 'https://yourcompany.com',
                                  keyboardType: TextInputType.url,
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
                                  text: 'Cancel',
                                  onPressed: () => Navigator.pop(context),
                                  type: AppButtonType.secondary,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spacingLg),
                              Expanded(
                                child: AppButton(
                                  text: 'Save Changes',
                                  onPressed: _isLoading ? null : _saveProfile,
                                  isLoading: _isLoading,
                                  gradient: AppTheme.primaryGradient,
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: AppTheme.spacingXl),
                        ],
                      ),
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
