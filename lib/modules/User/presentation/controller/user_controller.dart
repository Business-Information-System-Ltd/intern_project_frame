import 'package:flutter/foundation.dart';

import '../../data/dto/user_update_request.dart';
import '../../data/repository/user_repository.dart';
import '../../domain/model/user.dart';

class UserController extends ChangeNotifier {
  final UserRepository repository;

  UserController({required this.repository});

  User? _user;
  bool _isLoading = false;
  bool _isDisposed = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> getProfile() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notifySafely();

    try {
      _user = await repository.getProfile();
    } catch (e) {
      _errorMessage = 'Could not load profile. Please try again.';
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  Future<bool> updateProfile(UserUpdateRequest request) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    _notifySafely();

    try {
      _user = await repository.updateProfile(request);
      return true;
    } catch (e) {
      _errorMessage = 'Could not update profile. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}