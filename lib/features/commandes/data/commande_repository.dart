import 'package:dio/dio.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/services/api_service.dart';

class CommandeRepository {
  final ApiService _apiService;

  CommandeRepository(this._apiService);

  // Merchant
  Future<CommandeModel> createCommande(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('/api/commandes', data: data);
      final responseData = response.data['data'] ?? response.data;
      return CommandeModel.fromJson(responseData);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant
  Future<CommandeModel> updateCommande(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put('/api/commandes/$id', data: data);
      final responseData = response.data['data'] ?? response.data;
      return CommandeModel.fromJson(responseData);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant / Livreur
  Future<CommandeModel> getCommandeDetails(int id) async {
    try {
      final response = await _apiService.get('/api/commandes/$id');
      final data = response.data['data'] ?? response.data;
      return CommandeModel.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant
  Future<List<CommandeModel>> getCommandesMerchant() async {
    try {
      final response = await _apiService.get('/api/commandes');
      final List data = response.data['data'] ?? response.data;
      return data.map((json) => CommandeModel.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant
  Future<void> deleteCommande(int id) async {
    try {
      await _apiService.delete('/api/commandes/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>?> getClientByTelephone(String telephone) async {
    try {
      final response = await _apiService.get('/api/clients/by-telephone/$telephone');
      final data = response.data['data'] ?? response.data;
      return Map<String, dynamic>.from(data);
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return null;
      }
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic e) {
    if (e is DioException && e.response != null) {
      return Exception(e.response?.data['status_message'] ?? 'Erreur API inconnue');
    }
    return Exception('Erreur réseau ou interne');
  }
}
