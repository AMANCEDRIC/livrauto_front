import 'package:dio/dio.dart';
import 'package:livrauto/services/api_service.dart';

class PaiementModel {
  final int commandeId;
  final String reference;
  final String? lienPaiement;
  final String? lienToken;       // ✅ Token pour le polling sécurisé
  final String? lienExpireAt;
  final double montantTotal;
  final double montantMarchand;
  final double montantLivreur;
  final double montantPlateforme;
  final String statut;
  final String gateway;

  PaiementModel({
    required this.commandeId,
    required this.reference,
    this.lienPaiement,
    this.lienToken,
    this.lienExpireAt,
    required this.montantTotal,
    required this.montantMarchand,
    required this.montantLivreur,
    required this.montantPlateforme,
    required this.statut,
    required this.gateway,
  });

  factory PaiementModel.fromJson(Map<String, dynamic> json) {
    return PaiementModel(
      commandeId: json['commandeId'] ?? 0,
      reference: json['reference'] ?? '',
      lienPaiement: json['lienPaiement'],
      lienToken: json['lienToken'],
      lienExpireAt: json['lienExpireAt'],
      montantTotal: _toDouble(json['montantTotal']),
      montantMarchand: _toDouble(json['montantMarchand']),
      montantLivreur: _toDouble(json['montantLivreur']),
      montantPlateforme: _toDouble(json['montantPlateforme']),
      statut: json['statut'] ?? 'AUCUN',
      gateway: json['gateway'] ?? 'cinetpay',
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  bool get estPaye => statut == 'CONFIRME';
  bool get aUnLien => lienPaiement != null && lienPaiement!.isNotEmpty;
}

class PaiementRepository {
  final ApiService _api;

  PaiementRepository({ApiService? api}) : _api = api ?? ApiService();

  Future<PaiementModel> genererLien(int commandeId) async {
    try {
      final response = await _api.post('/api/paiements/generer-lien/$commandeId', data: {});
      return PaiementModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['status_message'] ?? 'Erreur génération du lien');
    }
  }

  // ✅ SECURITE: utilise le lienToken (opaque) au lieu de l'ID numérique
  Future<PaiementModel> verifierStatut(String lienToken) async {
    try {
      final response = await _api.get('/api/paiements/statut/token/$lienToken');
      return PaiementModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['status_message'] ?? 'Erreur vérification statut');
    }
  }

  Future<PaiementModel> declarerPaiementEspeces(int commandeId) async {
    try {
      final response = await _api.post('/api/paiements/$commandeId/cash', data: {});
      return PaiementModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.response?.data['status_message'] ?? 'Erreur lors du paiement en espèces');
    }
  }
}
