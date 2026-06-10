import 'package:livrauto/features/paiement/models/paiement_model.dart';
import 'package:livrauto/services/api_service.dart';

/// Appels API ImpactPay (génération lien, statut paiement).
class PaiementRepository {
  PaiementRepository({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<PaiementModel> genererLienPaiement(String commandeId) async {
    // TODO: remplacer par POST /paiements/impactpay
    final response = await _api.post<Map<String, dynamic>>(
      '/paiements/lien',
      data: {'commande_id': commandeId},
    );
    return PaiementModel.fromJson(response.data!);
  }

  Future<PaiementModel> getStatutPaiement(String paiementId) async {
    final response = await _api.get<Map<String, dynamic>>(
      '/paiements/$paiementId',
    );
    return PaiementModel.fromJson(response.data!);
  }
}
