// lib/providers/profile_provider.dart
import 'package:flutter/material.dart';
import '../core/api/api_service.dart';
import '../models/profile_image.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileImage? _profileImage;
  bool isLoading = false;
  String? error;

  /// The current profile image URL, or null if not set.
  String? get imageUrl => _profileImage?.imageUrl;
  bool get hasImage => _profileImage?.hasImage == true;

// ================= LOAD PROFILE IMAGE =================
  Future<void> loadProfileImage(String userId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final result = await ApiService.getProfileImage(userId);
      _profileImage = result;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

// ================= PICK IMAGE FROM GALLERY =================
  Future<bool> pickImageFromGallery() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final path = await ApiService.pickImageFromGallery();
      if (path != null) {
        _profileImage = ProfileImage.fromLocal(path);
        return true;
      }
      return false;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

// ================= PICK IMAGE FROM CAMERA =================
  Future<bool> pickImageFromCamera() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final path = await ApiService.pickImageFromCamera();
      if (path != null) {
        _profileImage = ProfileImage.fromLocal(path);
        return true;
      }
      return false;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

// ================= UPLOAD PROFILE IMAGE =================
  Future<bool> uploadProfileImage(String userId) async {
    if (_profileImage == null || _profileImage!.localPath == null) {
      error = 'No image to upload';
      return false;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final result = await ApiService.uploadProfileImage(
          userId, _profileImage!.localPath!);
      _profileImage = result;
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

// ================= DELETE PROFILE IMAGE =================
  Future<bool> deleteProfileImage(String userId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await ApiService.deleteProfileImage(userId);
      _profileImage = null;
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

// ================= REMOVE IMAGE (LOCAL ONLY) =================
  void removeImage() {
    _profileImage = null;
    error = null;
    notifyListeners();
  }

// ================= CLEAR (LOCAL ONLY) =================
  void clear() {
    _profileImage = null;
    error = null;
    notifyListeners();
  }
}
