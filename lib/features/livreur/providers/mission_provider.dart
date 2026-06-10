import 'package:flutter/foundation.dart';
import 'package:livrauto/features/livreur/data/mission_repository.dart';
import 'package:livrauto/features/paiement/models/commande_model.dart';

class MissionProvider extends ChangeNotifier {
  MissionProvider({MissionRepository? repository})
      : _repository = repository ?? MissionRepository();

  final MissionRepository _repository;

  List<CommandeModel> _missions = [];
  bool _loading = false;
  String? _error;

  List<CommandeModel> get missions => _missions;
  bool get isLoading => _loading;
  String? get error => _error;
  int get soldeMois => _repository.gainsMois(_missions);
  int get gainsJour => _repository.gainsDuJour(_missions);
  List<int> get gainsSemaine => _repository.gainsParJourSemaine(_missions);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _missions = await _repository.fetchMissions();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> confirmerLivraison(String commandeId) async {
    try {
      await _repository.confirmerLivraison(commandeId);
      final index = _missions.indexWhere((m) => m.id == commandeId);
      if (index >= 0) {
        _missions[index] = _missions[index].copyWith(
          status: CommandeStatus.enAttentePaiement,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  CommandeModel? findById(String id) {
    try {
      return _missions.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}
