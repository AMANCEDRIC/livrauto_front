import 'package:dio/dio.dart';
import 'package:livrauto/core/models/user_model.dart';
import 'package:livrauto/services/api_service.dart';
import 'package:livrauto/services/storage_service.dart';

class AuthRepository {
  AuthRepository({ApiService? api, StorageService? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? StorageService();

  final ApiService _api;
  final StorageService _storage;

  Future<UserModel> login({
    required String telephone,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        '/api/auth/login',
        data: {
          'telephone': telephone,
          'motDePasse': password,
        },
      );
      
      final data = response.data['data'];
      final user = UserModel.fromJson(data);
      
      if (user.token != null) {
        await _storage.saveToken(user.token!);
        await _storage.saveUserId(user.id.toString());
        await _storage.saveRole(user.role);
      }
      return user;
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(e.response?.data['status_message'] ?? 'Erreur lors de la connexion');
      } else {
        throw Exception('Erreur réseau');
      }
    }
  }

  Future<UserModel> register({
    required String nom,
    required String prenom,
    required String telephone,
    required String password,
    required String confirmPassword,
    required String role,
  }) async {
    try {
      final response = await _api.post(
        '/api/auth/register',
        data: {
          'nom': nom,
          'prenom': prenom,
          'telephone': telephone,
          'motDePasse': password,
          'confirmationMotDePasse': confirmPassword,
          'role': role,
        },
      );
      
      final data = response.data['data'];
      final user = UserModel.fromJson(data);
      
      if (user.token != null) {
        await _storage.saveToken(user.token!);
        await _storage.saveUserId(user.id.toString());
        await _storage.saveRole(user.role);
      }
      return user;
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(e.response?.data['status_message'] ?? 'Erreur lors de l\'inscription');
      } else {
        throw Exception('Erreur réseau');
      }
    }
  }

  Future<UserModel> getProfile() async {
    try {
      // Pour l'instant on utilise un endpoint qui existe ou on va le créer.
      // On va utiliser le login sans mot de passe ? Non, on va créer GET /api/profile
      final response = await _api.get('/api/profile');
      final data = response.data['data'];
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(e.response?.data['status_message'] ?? 'Erreur récupération profil');
      } else {
        throw Exception('Erreur réseau');
      }
    }
  }

  Future<UserModel> updateMobileMoney({
    required String numeroMobileMoney,
    required String operateurMobileMoney,
  }) async {
    try {
      final response = await _api.put(
        '/api/profile/mobile-money',
        data: {
          'numeroMobileMoney': numeroMobileMoney,
          'operateurMobileMoney': operateurMobileMoney,
        },
      );
      
      final data = response.data['data'];
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(e.response?.data['status_message'] ?? 'Erreur lors de la mise à jour du profil');
      } else {
        throw Exception('Erreur réseau');
      }
    }
  }

  Future<String?> getStoredRole() async {
    return await _storage.getRole();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getToken();
    return token != null;
  }

  Future<void> logout() => _storage.clear();
}
