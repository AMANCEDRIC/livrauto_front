import 'package:flutter/foundation.dart';
import 'package:livrauto/core/models/user_model.dart';
import 'package:livrauto/features/auth/data/auth_repository.dart';
import 'package:livrauto/services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  UserModel? _user;
  String? _role;
  bool _loading = false;
  bool _initialized = false;
  String? _error;

  UserModel? get user => _user;
  String? get role => _role;
  bool get isLoading => _loading;
  bool get isInitialized => _initialized;
  String? get error => _error;
  bool get isLoggedIn => _role != null;
  bool get isMerchant => _role?.toUpperCase() == 'MERCHANT' || _role?.toUpperCase() == 'MARCHAND';

  Future<void> init() async {
    _role = await _repository.getStoredRole();
    if (_role != null) {
      try {
        _user = await _repository.getProfile();
        // Lancer l'initialisation des notifications en arrière-plan
        NotificationService().init();
      } catch (e) {
        // Ignorer l'erreur, l'utilisateur devra peut-être se reconnecter
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<bool> login(String telephone, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.login(telephone: telephone, password: password);
      _role = _user?.role;
      if (_user != null) {
        NotificationService().init();
      }
      return _user != null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String nom,
    required String prenom,
    required String telephone,
    required String password,
    required String confirmPassword,
    required String role,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.register(
        nom: nom,
        prenom: prenom,
        telephone: telephone,
        password: password,
        confirmPassword: confirmPassword,
        role: role,
      );
      _role = _user?.role;
      if (_user != null) {
        NotificationService().init();
      }
      return _user != null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateMobileMoney({
    required String numeroMobileMoney,
    required String operateurMobileMoney,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.updateMobileMoney(
        numeroMobileMoney: numeroMobileMoney,
        operateurMobileMoney: operateurMobileMoney,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    _role = null;
    notifyListeners();
  }
}
