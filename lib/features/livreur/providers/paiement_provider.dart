import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:livrauto/features/livreur/data/paiement_repository.dart';

class PaiementProvider extends ChangeNotifier {
  final PaiementRepository _repository;

  PaiementProvider({PaiementRepository? repository})
      : _repository = repository ?? PaiementRepository();

  final Map<int, PaiementModel> _paiements = {};
  bool _isLoading = false;
  String? _error;
  Timer? _pollingTimer;

  bool get isLoading => _isLoading;
  String? get error => _error;

  PaiementModel? getPaiement(int commandeId) => _paiements[commandeId];

  // ─── Générer le lien de paiement ─────────────────────────────────────────
  Future<PaiementModel?> genererLien(int commandeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final paiement = await _repository.genererLien(commandeId);
      _paiements[commandeId] = paiement;
      return paiement;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Polling : vérifie toutes les 5s si le client a payé ────────────────
  void demarrerPolling(int commandeId, String lienToken, {VoidCallback? onPaiementConfirme}) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      try {
        // ✅ Utilise le lienToken sécurisé au lieu de l'ID numérique
        final paiement = await _repository.verifierStatut(lienToken);
        _paiements[commandeId] = paiement;
        notifyListeners();
        if (paiement.estPaye) {
          arreterPolling();
          onPaiementConfirme?.call();
        }
      } catch (_) {
        // Silencieux — on réessaie au prochain tick
      }
    });
  }

  void arreterPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void dispose() {
    arreterPolling();
    super.dispose();
  }

  // ─── Déclarer le paiement en espèces (CASH) ──────────────────────────────
  Future<bool> declarerPaiementEspeces(int commandeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final paiement = await _repository.declarerPaiementEspeces(commandeId);
      _paiements[commandeId] = paiement;
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
