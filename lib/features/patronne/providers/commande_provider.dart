import 'package:flutter/foundation.dart';
import 'package:livrauto/features/paiement/models/commande_model.dart';
import 'package:livrauto/features/paiement/models/livreur_model.dart';
import 'package:livrauto/features/patronne/data/commande_repository.dart';

class CommandeProvider extends ChangeNotifier {
  CommandeProvider({CommandeRepository? repository})
      : _repository = repository ?? CommandeRepository();

  final CommandeRepository _repository;

  List<CommandeModel> _commandes = [];
  List<LivreurModel> _livreurs = [];
  bool _loading = false;
  String? _error;

  List<CommandeModel> get commandes => _commandes;
  List<LivreurModel> get livreurs => _livreurs;
  bool get isLoading => _loading;
  String? get error => _error;

  int get revenusJour => _repository.revenusDuJour(_commandes);
  int get coursesJour => _repository.coursesDuJour(_commandes);
  int get enAttente => _repository.enAttenteCount(_commandes);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _commandes = await _repository.fetchCommandes();
      _livreurs = await _repository.fetchLivreurs();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<CommandeModel?> create({
    required String clientNom,
    required String clientTelephone,
    required String adresse,
    required int montantColis,
    required int fraisLivraison,
    String? livreurId,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final cmd = await _repository.createCommande(
        clientNom: clientNom,
        clientTelephone: clientTelephone,
        adresse: adresse,
        montantColis: montantColis,
        fraisLivraison: fraisLivraison,
        livreurId: livreurId,
      );
      _commandes = [cmd, ..._commandes];
      return cmd;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  CommandeModel? findById(String id) {
    try {
      return _commandes.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
