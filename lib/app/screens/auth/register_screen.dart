import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_button.dart';
import '../../components/app_input.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _companyController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final AuthController _authController = Get.find<AuthController>();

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
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final company = _companyController.text.trim();
      final password = _passwordController.text;

      try {
        // Check if email already exists
        final emailExists = await _authController.emailExists(email);
        if (emailExists) {
          _showErrorSnackbar('An account with this email already exists. Please use a different email or sign in.');
          return;
        }

        final success = await _authController.register(
          name, 
          email, 
          password, 
          company: company.isNotEmpty ? company : null,
        );
        
        print('Registration result: $success');
        
        if (success) {
          print('Registration successful, navigating to dashboard');
          // Navigate to dashboard
          Get.offAllNamed('/dashboard');
        } else {
          print('Registration failed - success returned false');
          _showErrorSnackbar('Registration failed. Please try again.');
        }
      } catch (e) {
        print('Registration exception caught: $e');
        if (e.toString().contains('User with this email already exists')) {
          _showErrorSnackbar('An account with this email already exists. Please use a different email or sign in.');
        } else {
          _showErrorSnackbar('Registration failed: ${e.toString()}');
        }
      }
    }
  }

  void _showErrorSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigateToLogin() {
    Get.toNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingXl),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width > 900
                        ? 520
                        : (MediaQuery.of(context).size.width > 600 ? 460 : 420),
                  ),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadiusXLarge),
                      side: BorderSide(color: AppTheme.getBorderColor(context)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingHuge),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.disabled,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo
                            Container(
                              width: 90,
                              height: 90,
                              decoration: const BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Image.asset("assets/media/image/logo_icon_no_bg (1).png"),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXxxl),
                            
                            // Title
                            Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeXxxl,
                                fontWeight: AppTheme.fontWeightBold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingSm),
                            
                            // Subtitle
                            Text(
                              'Join us to start invoicing',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeMd,
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXxxl),
                            
                            // Full Name input
                            AppInput(
                              label: 'Full Name',
                              hint: 'Enter your full name',
                              controller: _nameController,
                              validateOnUnfocus: true,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your full name';
                                }
                                if (value.trim().length < 2) {
                                  return 'Name must be at least 2 characters';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXl),
                            
                            // Email input
                            AppInput(
                              label: 'Email',
                              hint: 'Enter your email',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              validateOnUnfocus: true,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }
                                final email = value.trim();
                                final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
                                if (!emailRegex.hasMatch(email)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXl),
                            
                            // Company input
                            AppInput(
                              label: 'Company',
                              hint: 'Enter company name',
                              controller: _companyController,
                              validateOnUnfocus: true,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your company name';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXl),
                            
                            // Password input
                            AppInput(
                              label: 'Password',
                              hint: 'Create a password',
                              controller: _passwordController,
                              obscureText: true,
                              validateOnUnfocus: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a password';
                                }
                                final trimmed = value.trim();
                                if (trimmed.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXl),
                            
                            // Confirm Password input
                            AppInput(
                              label: 'Confirm Password',
                              hint: 'Confirm your password',
                              controller: _confirmPasswordController,
                              obscureText: true,
                              validateOnUnfocus: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please confirm your password';
                                }
                                if (value.trim() != _passwordController.text.trim()) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXxxl),
                            
                            // Create Account button
                            SizedBox(
                              width: double.infinity,
                              child: AppButton(
                                text: 'Create Account',
                                onPressed: _handleRegister,
                                isLoading: false,
                                fullWidth: true,
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXl),
                            
                            // Sign in link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account? ',
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(context),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _navigateToLogin,
                                  child: const Text(
                                    'Sign In',
                                    style: TextStyle(
                                      color: AppTheme.primaryStart,
                                      fontWeight: AppTheme.fontWeightSemiBold,
                                    ),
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
