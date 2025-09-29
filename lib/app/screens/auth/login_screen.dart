import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/app_button.dart';
import '../../components/app_input.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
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
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _handleSignIn() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      try {
        final success = await _authController.login(email, password);
        
        if (success) {
          // Navigate to dashboard
          Get.offAllNamed('/dashboard');
        } else {
          _showErrorSnackbar('Invalid email or password. Please try again.');
        }
      } catch (e) {
        _showErrorSnackbar('Login failed. Please check your credentials and try again.');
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

  void _navigateToRegister() {
    Get.toNamed('/register');
  }

  void _navigateToForgotPassword() {
    Get.toNamed('/forgotPassword');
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
                                // child: Text(
                                //   '📄',
                                //   style: TextStyle(
                                //     fontSize: AppTheme.fontSizeHuge,
                                //     color: Colors.white,
                                //   ),
                                // ),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXxxl),
                            
                            // Title
                            Text(
                              'Welcome Back',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeXxxl,
                                fontWeight: AppTheme.fontWeightBold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingSm),
                            
                            // Subtitle
                            Text(
                              'Sign in to your account',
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
                            
                            // Password input
                            AppInput(
                              label: 'Password',
                              hint: 'Enter your password',
                              controller: _passwordController,
                              obscureText: true,
                              validateOnUnfocus: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                final trimmed = value.trim();
                                if (trimmed.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXxxl),
                            
                            // Sign in button
                            SizedBox(
                              width: double.infinity,
                              child: AppButton(
                                text: 'Sign In',
                                onPressed: _handleSignIn,
                                isLoading: false,
                                fullWidth: true,
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingLg),
                            
                            // Forgot password link
                            Center(
                              child: GestureDetector(
                                onTap: _navigateToForgotPassword,
                                child: Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppTheme.primaryStart,
                                    fontWeight: AppTheme.fontWeightMedium,
                                    fontSize: AppTheme.fontSizeSm,
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: AppTheme.spacingXl),
                            
                            // Sign up link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Don\'t have an account? ',
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(context),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _navigateToRegister,
                                  child: const Text(
                                    'Sign Up',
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
