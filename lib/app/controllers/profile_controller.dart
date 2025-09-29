import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../repositories/user_repository.dart';

class ProfileController extends GetxController {
  final _userRepo = UserRepository();

  // Observables
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  int? _userId;
  String? _userEmail;

  @override
  void onInit() {
    super.onInit();
    _loadSession().then((_) => loadProfile());
  }

  Future<void> _loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _userId = prefs.getInt('user_id');
      _userEmail = prefs.getString('user_email');
    } catch (e) {
      // ignore
    }
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    try {
      if (_userId != null) {
        currentUser.value = await _userRepo.getById(_userId!);
      } else if (_userEmail != null) {
        currentUser.value = await _userRepo.getUserByEmail(_userEmail!);
      }
    } catch (e) {
      // log error
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    String? company,
    String? phone,
    String? address,
    String? city,
    String? state,
    String? country,
    String? zipCode,
    String? gstNo,
    String? panNo,
    String? website,
    String? logo,
  }) async {
    if (currentUser.value == null) return false;
    isSaving.value = true;
    try {
      final now = DateTime.now().toIso8601String();
      final updated = currentUser.value!.copyWith(
        name: name,
        email: email,
        company: company,
        phone: phone,
        address: address,
        city: city,
        state: state,
        country: country,
        zipCode: zipCode,
        gstNo: gstNo,
        panNo: panNo,
        website: website,
        logo: logo,
        updatedAt: now,
      );
      final ok = await _userRepo.updateProfile(updated);
      if (ok) {
        currentUser.value = updated;
        // update saved email if changed
        if (_userEmail != email) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_email', email);
          _userEmail = email;
        }
      }
      return ok;
    } catch (_) {
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (currentUser.value?.id == null) return false;
    try {
      return await _userRepo.changePassword(currentUser.value!.id!, oldPassword, newPassword);
    } catch (_) {
      return false;
    }
  }

  Future<bool> deactivateAccount() async {
    if (currentUser.value?.id == null) return false;
    try {
      return await _userRepo.deactivateUser(currentUser.value!.id!);
    } catch (_) {
      return false;
    }
  }
}
