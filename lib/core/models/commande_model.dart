import 'package:livrauto/core/models/colis_model.dart';

enum CommandeStatus { enCours, enAttentePaiement, livre, annule, payee }

class CommandeModel {
  final int? id;
  final String? reference;
  final int? missionId;
  final int? clientId;
  final String? clientNom;
  final String? clientTelephone;
  final String adresseLivraison;
  final String? notesLivraison;
  final double fraisLivraison;
  final double? montantColis;
  final double? montantTotal;
  final double? commissionPlateforme;
  final String? statut;
  final String? lienPaiement;
  final Map<String, dynamic>? paiement;
  final List<ColisModel> colis;

  CommandeStatus get status {
    switch (statut) {
      case 'EN_COURS':
      case 'EN_COURS_DE_LIVRAISON':
        return CommandeStatus.enCours;
      case 'LIVRE':
        return CommandeStatus.livre;
      case 'ANNULEE':
        return CommandeStatus.annule;
      case 'PAYEE':
        return CommandeStatus.payee;
      case 'CREEE':
      case 'EN_ATTENTE':
      default:
        return CommandeStatus.enAttentePaiement;
    }
  }

  CommandeModel({
    this.id,
    this.reference,
    this.missionId,
    this.clientId,
    this.clientNom,
    this.clientTelephone,
    required this.adresseLivraison,
    this.notesLivraison,
    required this.fraisLivraison,
    this.montantColis,
    this.montantTotal,
    this.commissionPlateforme,
    this.statut,
    this.lienPaiement,
    this.paiement,
    required this.colis,
  });

  factory CommandeModel.fromJson(Map<String, dynamic> json) {
    var list = json['colis'] as List? ?? [];
    List<ColisModel> colisList = list.map((i) => ColisModel.fromJson(i)).toList();

    // The API returns a nested 'client' object, not a flat 'clientId'
    final clientObj = json['client'] as Map<String, dynamic>?;

    return CommandeModel(
      id: (json['id'] as num?)?.toInt(),
      reference: json['reference'],
      missionId: (json['missionId'] as num?)?.toInt(),
      clientId: clientObj != null ? (clientObj['id'] as num?)?.toInt() : (json['clientId'] as num?)?.toInt(),
      clientNom: clientObj?['nom'],
      clientTelephone: clientObj?['telephone'],
      adresseLivraison: json['adresseLivraison'] ?? '',
      notesLivraison: json['notesLivraison'],
      fraisLivraison: json['fraisLivraison'] != null ? (json['fraisLivraison'] as num).toDouble() : 0.0,
      montantColis: json['montantColis'] != null ? (json['montantColis'] as num).toDouble() : null,
      montantTotal: json['montantTotal'] != null ? (json['montantTotal'] as num).toDouble() : null,
      commissionPlateforme: json['commissionPlateforme'] != null ? (json['commissionPlateforme'] as num).toDouble() : null,
      statut: json['statut'],
      lienPaiement: json['lienPaiement'],
      paiement: json['paiement'] as Map<String, dynamic>?,
      colis: colisList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (reference != null) 'reference': reference,
      if (missionId != null) 'missionId': missionId,
      if (clientId != null) 'clientId': clientId,
      'adresseLivraison': adresseLivraison,
      if (notesLivraison != null) 'notesLivraison': notesLivraison,
      'fraisLivraison': fraisLivraison,
      if (montantColis != null) 'montantColis': montantColis,
      if (montantTotal != null) 'montantTotal': montantTotal,
      if (statut != null) 'statut': statut,
      if (lienPaiement != null) 'lienPaiement': lienPaiement,
      if (paiement != null) 'paiement': paiement,
      'colis': colis.map((e) => e.toJson()).toList(),
    };
  }
}
