enum CommandeStatus { enCours, enAttentePaiement, livre, annule }

class CommandeModel {
  const CommandeModel({
    required this.id,
    required this.clientNom,
    required this.clientTelephone,
    required this.adresse,
    required this.montantColis,
    required this.fraisLivraison,
    required this.status,
    this.livreurId,
    this.livreurNom,
    this.createdAt,
  });

  final String id;
  final String clientNom;
  final String clientTelephone;
  final String adresse;
  final int montantColis;
  final int fraisLivraison;
  final CommandeStatus status;
  final String? livreurId;
  final String? livreurNom;
  final DateTime? createdAt;

  int get montantClient => montantColis + fraisLivraison;

  CommandeModel copyWith({
    String? id,
    String? clientNom,
    String? clientTelephone,
    String? adresse,
    int? montantColis,
    int? fraisLivraison,
    CommandeStatus? status,
    String? livreurId,
    String? livreurNom,
    DateTime? createdAt,
  }) {
    return CommandeModel(
      id: id ?? this.id,
      clientNom: clientNom ?? this.clientNom,
      clientTelephone: clientTelephone ?? this.clientTelephone,
      adresse: adresse ?? this.adresse,
      montantColis: montantColis ?? this.montantColis,
      fraisLivraison: fraisLivraison ?? this.fraisLivraison,
      status: status ?? this.status,
      livreurId: livreurId ?? this.livreurId,
      livreurNom: livreurNom ?? this.livreurNom,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory CommandeModel.fromJson(Map<String, dynamic> json) {
    return CommandeModel(
      id: json['id'] as String,
      clientNom: json['client_nom'] as String,
      clientTelephone: json['client_telephone'] as String,
      adresse: json['adresse'] as String,
      montantColis: json['montant_colis'] as int,
      fraisLivraison: json['frais_livraison'] as int,
      status: CommandeStatus.values.byName(json['status'] as String),
      livreurId: json['livreur_id'] as String?,
      livreurNom: json['livreur_nom'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'client_nom': clientNom,
        'client_telephone': clientTelephone,
        'adresse': adresse,
        'montant_colis': montantColis,
        'frais_livraison': fraisLivraison,
        'status': status.name,
        'livreur_id': livreurId,
        'livreur_nom': livreurNom,
        'created_at': createdAt?.toIso8601String(),
      };
}
