import 'package:flutter/foundation.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/features/missions/data/mission_repository.dart';
import 'package:livrauto/services/api_service.dart';

class MissionProvider extends ChangeNotifier {
  final MissionRepository _repository;

  MissionProvider({MissionRepository? repository})
      : _repository = repository ?? MissionRepository(ApiService());

  List<MissionModel> _missions = [];
  bool _loading = false;
  String? _error;

  List<MissionModel> get missions => _missions;
  bool get isLoading => _loading;
  String? get error => _error;

  // Getters pour compatibilité UI gains — calculés localement
  int get gainsJour => 0;
  int get soldeMois => 0;
  List<int> get gainsSemaine => List.filled(7, 0);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _missions = await _repository.getMissionsLivreur();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  MissionModel? findById(int id) {
    try {
      return _missions.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}
