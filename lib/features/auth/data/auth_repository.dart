import 'package:livrauto/services/api_service.dart';
import 'package:livrauto/services/storage_service.dart';

enum UserRole { patronne, livreur }

class AuthRepository {
  AuthRepository({ApiService? api, StorageService? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? StorageService();

  final ApiService _api;
  final StorageService _storage;

  Future<UserRole?> login({
    required String email,
    required String password,
  }) async {
    // TODO: POST /auth/login — mock local en attendant le backend
    await _storage.saveToken('mock_jwt_token');
    await _storage.saveUserId('user_1');
    final role = email.contains('livreur') ? UserRole.livreur : UserRole.patronne;
    await _storage.saveRole(role.name);
    return role;
  }

  Future<UserRole?> register({
    required String nom,
    required String email,
    required String telephone,
    required String password,
    required UserRole role,
  }) async {
    try {
      await _api.post('/auth/register', data: {
        'nom': nom,
        'email': email,
        'telephone': telephone,
        'password': password,
        'role': role.name,
      });
    } catch (_) {
      // Backend indisponible — mock local comme pour login
    }
    await _storage.saveRole(role.name);
    return login(email: email, password: password);
  }

  Future<UserRole?> getStoredRole() async {
    final role = await _storage.getRole();
    if (role == null) return null;
    return UserRole.values.byName(role);
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getToken();
    return token != null;
  }

  Future<void> logout() => _storage.clear();
}
