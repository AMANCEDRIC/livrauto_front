import 'package:flutter/foundation.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/core/models/mission_summary_model.dart';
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

  Future<MissionModel?> assignLivreurByTelephone(int missionId, String telephone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedMission = await _repository.assignLivreurByTelephone(missionId, telephone);
      final idx = _missions.indexWhere((m) => m.id == missionId);
      if (idx != -1) {
        _missions[idx] = updatedMission;
      }
      return updatedMission;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<MissionModel?> assignLivreurById(int missionId, int livreurId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedMission = await _repository.assignLivreurById(missionId, livreurId);
      final idx = _missions.indexWhere((m) => m.id == missionId);
      debugPrint('[MissionProvider] assignLivreurById: missionId=$missionId, idx=$idx');
      if (idx != -1) {
        _missions[idx] = updatedMission;
        debugPrint('[MissionProvider] assignLivreurById: updated mission at idx $idx');
      } else {
        debugPrint('[MissionProvider] assignLivreurById: mission NOT FOUND in _missions list! _missions.length=${_missions.length}');
        for (var m in _missions) {
          debugPrint('  - in list: id=${m.id}');
        }
      }
      return updatedMission;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return null;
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

  Future<MissionSummaryModel?> terminerMission(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final summary = await _repository.terminerMission(id);
      final idx = _missions.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _missions[idx] = _missions[idx].copyWith(statut: 'TERMINEE');
      }
      return summary;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<CommandeModel?> marquerCommandeEchouee(int missionId, int commandeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedCommande = await _repository.marquerCommandeEchouee(missionId, commandeId);
      return updatedCommande;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
