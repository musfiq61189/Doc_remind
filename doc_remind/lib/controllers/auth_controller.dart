import 'dart:io';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:doc_remind/models/user_model.dart';
import 'package:doc_remind/services/database_service.dart';

class AuthController extends GetxController {
  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final user = Rx<UserModel?>(null);
  late SharedPreferences prefs;
  final ImagePicker imagePicker = ImagePicker();

  @override
  Future<void> onInit() async {
    super.onInit();
    prefs = await SharedPreferences.getInstance();
    _loadUserFromPrefs();
  }

  // 🔥 ADD THIS (IMPORTANT)
  Future<void> checkLogin() async {
    _loadUserFromPrefs();
  }

  // 🔥 AUTO LOGIN
  void _loadUserFromPrefs() {
    try {
      final userJson = prefs.getString('currentUser');
      if (userJson != null) {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        user.value = UserModel.fromJson(userMap);
        isLoggedIn.value = true;
      } else {
        isLoggedIn.value = false;
      }
    } catch (e) {
      print('Error loading user: $e');
      isLoggedIn.value = false;
    }
  }

  // 🔥 CREATE ACCOUNT (ONLY ONCE)
  Future<bool> createUser({
    required String name,
    String? email,
    String? phone,
    String? bloodGroup,
  }) async {
    try {
      isLoading.value = true;

      // ❗ Prevent duplicate account
      final existingUser = prefs.getString('currentUser');
      if (existingUser != null) {
        Get.snackbar('Error', 'Account already exists. Please login.');
        return false;
      }

      if (name.trim().isEmpty) {
        Get.snackbar('Error', 'Name is required');
        return false;
      }

      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        email: email?.isNotEmpty == true ? email! : 'local_user@local.app',
        phone: phone ?? '',
        dateOfBirth: DateTime.now(),
        bloodGroup: bloodGroup ?? 'O+',
      );

      // Save to database
      await DatabaseService.saveUser(newUser);

      // Save locally
      await prefs.setString('currentUser', jsonEncode(newUser.toJson()));

      user.value = newUser;
      isLoggedIn.value = true;

      Get.snackbar('Success', 'Account created successfully');

      // 👉 Navigate to home
      Get.offAllNamed('/home');

      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed: ${e.toString()}');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // 🔥 SIMPLE LOGIN
  Future<void> login() async {
    final userJson = prefs.getString('currentUser');

    if (userJson != null) {
      final userMap = jsonDecode(userJson);
      user.value = UserModel.fromJson(userMap);
      isLoggedIn.value = true;

      Get.offAllNamed('/home');
    } else {
      Get.snackbar('Error', 'No account found. Please create one.');
    }
  }

  // 🔥 LOGOUT
  Future<void> logout() async {
  try {
    // ❗ user data delete করবা না

    isLoggedIn.value = false;

    Get.offAllNamed('/login');

    Get.snackbar('Success', 'Logged out successfully');
  } catch (e) {
    Get.snackbar('Error', 'Logout failed');
  }
}

  // 🔥 UPDATE PROFILE
  Future<void> updateProfile({
    required String name,
    required String phone,
    required String bloodGroup,
  }) async {
    try {
      isLoading.value = true;

      if (user.value != null) {
        final updatedUser = user.value!.copyWith(
          name: name,
          phone: phone,
          bloodGroup: bloodGroup,
        );

        await DatabaseService.saveUser(updatedUser);
        await prefs.setString(
            'currentUser', jsonEncode(updatedUser.toJson()));

        user.value = updatedUser;

        Get.snackbar('Success', 'Profile updated');
      }
    } catch (e) {
      Get.snackbar('Error', 'Update failed');
    } finally {
      isLoading.value = false;
    }
  }

  // 🔥 UPDATE PROFILE IMAGE
  Future<bool> updateProfileImage() async {
    try {
      isLoading.value = true;

      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return false;

      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'profile_${user.value!.id}.jpg';
      final path = '${appDir.path}/$fileName';

      final savedImage = await File(image.path).copy(path);

      final updatedUser =
          user.value!.copyWith(profileImagePath: savedImage.path);

      await DatabaseService.saveUser(updatedUser);
      await prefs.setString(
          'currentUser', jsonEncode(updatedUser.toJson()));

      user.value = updatedUser;

      Get.snackbar('Success', 'Profile image updated');

      return true;
    } catch (e) {
      Get.snackbar('Error', 'Image update failed');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}