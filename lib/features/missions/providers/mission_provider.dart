import 'package:flutter/foundation.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/features/missions/data/mission_repository.dart';
import 'package:livrauto/services/api_service.dart';

class MissionProvider extends ChangeNotifier {
  final MissionRepository _repository;

  MissionProvider({MissionRepository? repository}) : _repository = repository ?? MissionRepository(ApiService());

  List<MissionModel> _missions = [];
  bool _isLoading = false;
  String? _error;

  List<MissionModel> get missions => _missions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Getters pour compatibilité UI gains — calculés localement
  int get gainsJour => 0;
  int get soldeMois => 0;
  List<int> get gainsSemaine => List.filled(7, 0);

  Future<void> fetchMissions(bool isMerchant) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (isMerchant) {
        _missions = await _repository.getMissionsMerchant();
      } else {
        _missions = await _repository.getMissionsLivreur();
      }
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createMission(String description, {required String titre, int? livreurId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newMission = await _repository.createMission(description, titre: titre, livreurId: livreurId);
      _missions.insert(0, newMission);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteMission(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteMission(id);
      _missions.removeWhere((m) => m.id == id);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> assignLivreurByTelephone(int missionId, String telephone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedMission = await _repository.assignLivreurByTelephone(missionId, telephone);
      final idx = _missions.indexWhere((m) => m.id == missionId);
      if (idx != -1) {
        _missions[idx] = updatedMission;
      }
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> assignLivreurById(int missionId, int livreurId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedMission = await _repository.assignLivreurById(missionId, livreurId);
      final idx = _missions.indexWhere((m) => m.id == missionId);
      if (idx != -1) {
        _missions[idx] = updatedMission;
      }
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> fetchMesLivreurs() async {
    try {
      return await _repository.fetchMesLivreurs();
    } catch (e) {
      debugPrint('[MissionProvider] fetchMesLivreurs error: $e');
      return [];
    }
  }
}
