import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../repositories/user_repository.dart';
import '../services/backup_service.dart';

class AuthController extends GetxController {
  final UserRepository _userRepository = Get.find<UserRepository>();

  // Observable variables
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoggedIn = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }

  // Check if user is already logged in
  Future<void> _checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId != null) {
        final user = await _userRepository.getById(userId);
        if (user != null && user.isActive) {
          currentUser.value = user;
          isLoggedIn.value = true;
          // Attempt Drive sync on app start if user session exists
          // Replace with:
          final backupService = Get.find<BackupService>();
          await backupService.syncFromDriveIfNeeded();
          await backupService.loadSyncMode(); // Load preference first
          backupService.startAutoSync(); // Will only start if auto mode
        } else {
          await logout();
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
    }
  }

  // Login user
  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;

      final user = await _userRepository.login(email, password);
      if (user != null) {
        currentUser.value = user;
        isLoggedIn.value = true;

        // Save user session
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', user.id!);
        await prefs.setString('user_email', user.email);

        // After login, pull from Drive if needed and start background auto-sync
        // Replace with:
        final backupService = Get.find<BackupService>();
        await backupService.syncFromDriveIfNeeded();
        await backupService.loadSyncMode(); // Load preference first
        backupService.startAutoSync(); // Will only start if auto mode

        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Register new user
  Future<bool> register(String name, String email, String password,
      {String? company}) async {
    try {
      print('Starting registration for: $email');
      isLoading.value = true;

      print('Calling repository register method...');
      final user = await _userRepository.register(name, email, password,
          company: company);
      print('Repository returned user: ${user?.id}');

      if (user != null) {
        currentUser.value = user;
        isLoggedIn.value = true;

        // Save user session
        print('Saving user session...');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', user.id!);
        await prefs.setString('user_email', user.email);
        print('Registration successful for user ID: ${user.id}');

        // New user: start auto-sync (no Drive backup expected yet)
        // Replace with:
        final backupService = Get.find<BackupService>();
        await backupService.syncFromDriveIfNeeded();
        await backupService.loadSyncMode(); // Load preference first
        backupService.startAutoSync(); // Will only start if auto mode

        return true;
      }
      print('Repository returned null user');
      return false;
    } catch (e) {
      print('Registration error in AuthController: $e');
      print('Error type: ${e.runtimeType}');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      currentUser.value = null;
      isLoggedIn.value = false;

      // Clear user session
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('user_email');

      // Stop auto-sync on logout
      final backupService = Get.find<BackupService>();
      backupService.stopAutoSync();

      // Navigate to login screen
      Get.offAllNamed('/login');
    } catch (e) {
      print('Logout error: $e');
    }
  }

  // Update user profile
  Future<bool> updateProfile(User updatedUser) async {
    try {
      isLoading.value = true;

      final success = await _userRepository.updateProfile(updatedUser);
      if (success) {
        currentUser.value = updatedUser;
        return true;
      }
      return false;
    } catch (e) {
      print('Update profile error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Change password
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    try {
      isLoading.value = true;

      if (currentUser.value?.id == null) return false;

      final success = await _userRepository.changePassword(
        currentUser.value!.id!,
        oldPassword,
        newPassword,
      );

      return success;
    } catch (e) {
      print('Change password error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Reset password
  Future<bool> resetPassword(String email, String newPassword) async {
    try {
      isLoading.value = true;

      final success = await _userRepository.resetPassword(email, newPassword);
      return success;
    } catch (e) {
      print('Reset password error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final user = await _userRepository.getUserByEmail(email);
      return user != null;
    } catch (e) {
      print('Email check error: $e');
      return false;
    }
  }

  // Get user display name
  String get displayName => currentUser.value?.name ?? 'User';

  // Get user email
  String get userEmail => currentUser.value?.email ?? '';

  // Get user company
  String get userCompany => currentUser.value?.company ?? 'Your Company';
}
