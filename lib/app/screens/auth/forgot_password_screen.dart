import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_button.dart';
import '../../components/app_input.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  final AuthController _authController = Get.find<AuthController>();
  bool _emailVerified = false;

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
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleVerifyEmail() async {
    if (_emailController.text.trim().isEmpty) {
      _showErrorSnackbar('Please enter your email address');
      return;
    }

    final email = _emailController.text.trim();
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(email)) {
      _showErrorSnackbar('Please enter a valid email address');
      return;
    }

    try {
      print('Checking email: $email');
      final emailExists = await _authController.emailExists(email);
      print('Email exists result: $emailExists');
      
      if (emailExists) {
        setState(() {
          _emailVerified = true;
        });
        _showSuccessSnackbar('Email verified! Please enter your new password.');
      } else {
        _showErrorSnackbar('No account found with this email address. Please check the email or create a new account.');
      }
    } catch (e) {
      print('Email verification error: $e');
      _showErrorSnackbar('Failed to verify email. Please try again.');
    }
  }

  void _handleResetPassword() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final newPassword = _newPasswordController.text;

      try {
        final success = await _authController.resetPassword(email, newPassword);
        
        if (success) {
          _showSuccessSnackbar('Password reset successfully! You can now sign in with your new password.');
          await Future.delayed(const Duration(seconds: 2));
          Get.offAllNamed('/login');
        } else {
          _showErrorSnackbar('Failed to reset password. Please try again.');
        }
      } catch (e) {
        _showErrorSnackbar('Password reset failed. Please try again.');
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

  void _showSuccessSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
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
                              'Reset Password',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeXxxl,
                                fontWeight: AppTheme.fontWeightBold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingSm),
                            
                            // Subtitle
                            Text(
                              _emailVerified 
                                  ? 'Enter your new password'
                                  : 'Enter your email to reset password',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeMd,
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXxxl),
                            
                            // Email input
                            AppInput(
                              label: 'Email',
                              hint: 'Enter your email',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              enabled: !_emailVerified,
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
                            
                            if (!_emailVerified) ...[
                              const SizedBox(height: AppTheme.spacingXxxl),
                              
                              // Verify Email button
                              SizedBox(
                                width: double.infinity,
                                child: Obx(() => AppButton(
                                  text: 'Verify Email',
                                  onPressed: _handleVerifyEmail,
                                  isLoading: _authController.isLoading.value,
                                  fullWidth: true,
                                )),
                              ),
                            ],
                            
                            if (_emailVerified) ...[
                              const SizedBox(height: AppTheme.spacingXl),
                              
                              // New Password input
                              AppInput(
                                label: 'New Password',
                                hint: 'Enter new password',
                                controller: _newPasswordController,
                                obscureText: true,
                                validateOnUnfocus: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter a new password';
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
                                hint: 'Confirm new password',
                                controller: _confirmPasswordController,
                                obscureText: true,
                                validateOnUnfocus: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please confirm your password';
                                  }
                                  if (value.trim() != _newPasswordController.text.trim()) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                              ),
                              
                              const SizedBox(height: AppTheme.spacingXxxl),
                              
                              // Reset Password button
                              SizedBox(
                                width: double.infinity,
                                child: Obx(() => AppButton(
                                  text: 'Reset Password',
                                  onPressed: _handleResetPassword,
                                  isLoading: _authController.isLoading.value,
                                  fullWidth: true,
                                )),
                              ),
                            ],
                            
                            const SizedBox(height: AppTheme.spacingXl),
                            
                            // Back to login link
                            Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                Text(
                                  'Remember your password? ',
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
