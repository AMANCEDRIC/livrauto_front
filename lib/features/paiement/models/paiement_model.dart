enum PaiementOperateur { wave, orange, mtn, moov }

enum PaiementStatus { enAttente, confirme, echoue, expire }

class PaiementModel {
  const PaiementModel({
    required this.id,
    required this.commandeId,
    required this.montantTotal,
    required this.operateur,
    required this.status,
    this.lienPaiement,
    this.referenceTransaction,
    this.expireAt,
  });

  final String id;
  final String commandeId;
  final int montantTotal;
  final PaiementOperateur? operateur;
  final PaiementStatus status;
  final String? lienPaiement;
  final String? referenceTransaction;
  final DateTime? expireAt;

  factory PaiementModel.fromJson(Map<String, dynamic> json) {
    return PaiementModel(
      id: json['id'] as String,
      commandeId: json['commande_id'] as String,
      montantTotal: json['montant_total'] as int,
      operateur: json['operateur'] != null
          ? PaiementOperateur.values.byName(json['operateur'] as String)
          : null,
      status: PaiementStatus.values.byName(json['status'] as String),
      lienPaiement: json['lien_paiement'] as String?,
      referenceTransaction: json['reference_transaction'] as String?,
      expireAt: json['expire_at'] != null
          ? DateTime.parse(json['expire_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'commande_id': commandeId,
        'montant_total': montantTotal,
        'operateur': operateur?.name,
        'status': status.name,
        'lien_paiement': lienPaiement,
        'reference_transaction': referenceTransaction,
        'expire_at': expireAt?.toIso8601String(),
      };
}
