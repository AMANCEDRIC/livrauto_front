import 'package:flutter/foundation.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/features/commandes/data/commande_repository.dart';
import 'package:livrauto/services/api_service.dart';

class CommandeProvider extends ChangeNotifier {
  final CommandeRepository _repository;

  CommandeProvider({CommandeRepository? repository}) : _repository = repository ?? CommandeRepository(ApiService());

  List<CommandeModel> _commandes = [];
  bool _isLoading = false;
  String? _error;

  List<CommandeModel> get commandes => _commandes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get revenusJour {
    return _commandes.fold(0, (sum, c) => sum + (c.montantTotal ?? 0.0));
  }

  int get coursesJour => _commandes.length;

  int get enAttente {
    return _commandes.where((c) => c.statut == 'EN_ATTENTE' || c.statut == null).length;
  }

  Future<void> load() => fetchCommandesMerchant();

  CommandeModel? findById(int id) {
    try {
      return _commandes.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> fetchCommandesMerchant() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _commandes = await _repository.getCommandesMerchant();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCommande(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newCommande = await _repository.createCommande(data);
      _commandes.insert(0, newCommande);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCommande(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _repository.updateCommande(id, data);
      final index = _commandes.indexWhere((c) => c.id == id);
      if (index != -1) {
        _commandes[index] = updated;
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

  Future<bool> deleteCommande(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteCommande(id);
      _commandes.removeWhere((c) => c.id == id);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> fetchClientByTelephone(String telephone) async {
    try {
      return await _repository.getClientByTelephone(telephone);
    } catch (e) {
      debugPrint('[CommandeProvider] fetchClient error: $e');
      return null;
    }
  }
}
