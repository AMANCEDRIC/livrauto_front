import 'package:flutter/foundation.dart';
import 'package:livrauto/features/paiement/data/paiement_repository.dart';
import 'package:livrauto/features/paiement/models/paiement_model.dart';

class PaiementProvider extends ChangeNotifier {
  PaiementProvider({PaiementRepository? repository})
      : _repository = repository ?? PaiementRepository();

  final PaiementRepository _repository;

  PaiementModel? _paiementCourant;
  bool _loading = false;
  String? _error;

  PaiementModel? get paiementCourant => _paiementCourant;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> genererLien(String commandeId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _paiementCourant = await _repository.genererLienPaiement(commandeId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clear() {
    _paiementCourant = null;
    _error = null;
    notifyListeners();
  }
}
