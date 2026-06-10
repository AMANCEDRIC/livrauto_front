import 'package:flutter/foundation.dart';
import 'package:livrauto/features/auth/data/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  UserRole? _role;
  bool _loading = false;
  bool _initialized = false;
  String? _error;

  UserRole? get role => _role;
  bool get isLoading => _loading;
  bool get isInitialized => _initialized;
  String? get error => _error;
  bool get isLoggedIn => _role != null;

  Future<void> init() async {
    _role = await _repository.getStoredRole();
    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _role = await _repository.login(email: email, password: password);
      return _role != null;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String nom,
    required String email,
    required String telephone,
    required String password,
    required UserRole role,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _role = await _repository.register(
        nom: nom,
        email: email,
        telephone: telephone,
        password: password,
        role: role,
      );
      return _role != null;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _role = null;
    notifyListeners();
  }
}
