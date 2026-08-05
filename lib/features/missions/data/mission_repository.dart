import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/core/models/mission_summary_model.dart';
import 'package:livrauto/services/api_service.dart';

class MissionRepository {
  final ApiService _apiService;

  MissionRepository(this._apiService);

  // Merchant
  Future<MissionModel> createMission(String description, {required String titre, int? livreurId}) async {
    try {
      debugPrint('[MissionRepo] createMission: titre=$titre, description=$description');
      final response = await _apiService.post(
        '/api/missions',
        data: {
          'titre': titre,
          'description': description,
          'dateDepart': DateTime.now().toIso8601String(),
          if (livreurId != null) 'livreurId': livreurId,
        },
      );
      debugPrint('[MissionRepo] createMission raw response: ${response.data}');
      // FIX: extract the nested 'data' from the API envelope {status_code, data: {...}}
      final payload = response.data is Map && response.data.containsKey('data')
          ? response.data['data']
          : response.data;
      debugPrint('[MissionRepo] createMission payload: $payload');
      return MissionModel.fromJson(payload);
    } catch (e) {
      debugPrint('[MissionRepo] createMission error: $e');
      throw _handleError(e);
    }
  }

  // Merchant
  Future<List<MissionModel>> getMissionsMerchant() async {
    try {
      debugPrint('[MissionRepo] getMissionsMerchant: fetching...');
      final response = await _apiService.get('/api/missions');
      debugPrint('[MissionRepo] getMissionsMerchant status: ${response.statusCode}');
      final List data = response.data['data'] ?? response.data;
      debugPrint('[MissionRepo] getMissionsMerchant count: ${data.length}');
      return data.map((json) => MissionModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('[MissionRepo] getMissionsMerchant error: $e');
      throw _handleError(e);
    }
  }

  // Livreur
  Future<List<MissionModel>> getMissionsLivreur() async {
    try {
      final response = await _apiService.get('/api/missions/mes-missions');
      final List data = response.data['data'] ?? response.data;
      return data.map((json) => MissionModel.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant / Livreur
  Future<MissionModel> getMissionDetails(int id) async {
    try {
      debugPrint('[MissionRepo] getMissionDetails: id=$id');
      final response = await _apiService.get('/api/missions/$id');
      final data = response.data['data'] ?? response.data;
      debugPrint('[MissionRepo] getMissionDetails data: $data');
      return MissionModel.fromJson(data);
    } catch (e) {
      debugPrint('[MissionRepo] getMissionDetails error: $e');
      throw _handleError(e);
    }
  }

  // Merchant / Livreur
  Future<List<CommandeModel>> getMissionCommandes(int id) async {
    try {
      debugPrint('[MissionRepo] getMissionCommandes: missionId=$id');
      final response = await _apiService.get('/api/missions/$id/commandes');
      final List data = response.data['data'] ?? response.data;
      debugPrint('[MissionRepo] getMissionCommandes count: ${data.length}');
      return data.map((json) => CommandeModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint('[MissionRepo] getMissionCommandes error: $e');
      throw _handleError(e);
    }
  }

  // Merchant
  Future<void> deleteMission(int id) async {
    try {
      await _apiService.delete('/api/missions/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant
  Future<MissionModel> assignLivreurByTelephone(int missionId, String telephone) async {
    try {
      final response = await _apiService.patch(
        '/api/missions/$missionId/assigner-telephone',
        data: {'telephone': telephone},
      );
      final data = response.data['data'] ?? response.data;
      debugPrint('[MissionRepository] assignLivreurByTelephone response data: $data');
      return MissionModel.fromJson(data);
    } catch (e, stack) {
      debugPrint('[MissionRepository] Error in assignLivreurByTelephone: $e\n$stack');
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> fetchMesLivreurs() async {
    try {
      final response = await _apiService.get('/api/livreurs');
      final List data = response.data['data'] ?? response.data;
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<MissionModel> assignLivreurById(int missionId, int livreurId) async {
    try {
      final response = await _apiService.put(
        '/api/missions/$missionId/assigner-livreur',
        data: {'livreurId': livreurId},
      );
      final data = response.data['data'] ?? response.data;
      debugPrint('[MissionRepository] assignLivreurById response data: $data');
      return MissionModel.fromJson(data);
    } catch (e, stack) {
      debugPrint('[MissionRepository] Error in assignLivreurById: $e\n$stack');
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic e) {
    if (e is DioException && e.response != null) {
      return Exception(e.response?.data['status_message'] ?? 'Erreur API inconnue');
    }
    return Exception('Erreur réseau ou interne');
  }

  // Livreur
  Future<MissionSummaryModel> terminerMission(int id) async {
    try {
      final response = await _apiService.put('/api/missions/$id/terminer');
      final data = response.data['data'] ?? response.data;
      return MissionSummaryModel.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Livreur / Merchant — résumé persisté
  Future<MissionSummaryModel> getResumeMission(int id) async {
    try {
      final response = await _apiService.get('/api/missions/$id/resume');
      final data = response.data['data'] ?? response.data;
      return MissionSummaryModel.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Livreur — déclarer une remise d'espèces
  Future<RemiseEspecesModel> declarerRemise(int missionId, double montant, String typeRemise, {String? notes}) async {
    try {
      final response = await _apiService.post(
        '/api/missions/$missionId/remise',
        data: {
          'montant': montant,
          'typeRemise': typeRemise,
          if (notes != null) 'notes': notes,
        },
      );
      final data = response.data['data'] ?? response.data;
      return RemiseEspecesModel.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant — confirmer une remise
  Future<RemiseEspecesModel> confirmerRemise(int missionId, int remiseId) async {
    try {
      final response = await _apiService.put('/api/missions/$missionId/remise/$remiseId/confirmer');
      final data = response.data['data'] ?? response.data;
      return RemiseEspecesModel.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Merchant — rejeter une remise
  Future<RemiseEspecesModel> rejeterRemise(int missionId, int remiseId, String motifRejet) async {
    try {
      final response = await _apiService.put(
        '/api/missions/$missionId/remise/$remiseId/rejeter',
        data: {'motifRejet': motifRejet},
      );
      final data = response.data['data'] ?? response.data;
      return RemiseEspecesModel.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Livreur
  Future<CommandeModel> marquerCommandeEchouee(int missionId, int commandeId) async {
    try {
      final response = await _apiService.post('/api/missions/$missionId/commandes/$commandeId/echouer');
      final data = response.data['data'] ?? response.data;
      return CommandeModel.fromJson(data);
    } catch (e) {
      throw _handleError(e);
    }
  }
}
