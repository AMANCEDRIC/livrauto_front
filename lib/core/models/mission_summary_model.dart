import 'package:livrauto/core/models/mission_model.dart';

class RemiseEspecesModel {
  final int id;
  final int? missionId;
  final int? livreurId;
  final String? livreurNom;
  final double montant;
  final String typeRemise; // TOTALE | PARTIELLE
  final String statut; // EN_ATTENTE | CONFIRMEE | REJETEE
  final String? notes;
  final String? motifRejet;
  final DateTime? declaredAt;
  final DateTime? confirmedAt;

  RemiseEspecesModel({
    required this.id,
    this.missionId,
    this.livreurId,
    this.livreurNom,
    required this.montant,
    required this.typeRemise,
    required this.statut,
    this.notes,
    this.motifRejet,
    this.declaredAt,
    this.confirmedAt,
  });

  factory RemiseEspecesModel.fromJson(Map<String, dynamic> json) {
    return RemiseEspecesModel(
      id: (json['id'] as num).toInt(),
      missionId: (json['missionId'] as num?)?.toInt(),
      livreurId: (json['livreurId'] as num?)?.toInt(),
      livreurNom: json['livreurNom'],
      montant: (json['montant'] as num).toDouble(),
      typeRemise: json['typeRemise'] ?? 'TOTALE',
      statut: json['statut'] ?? 'EN_ATTENTE',
      notes: json['notes'],
      motifRejet: json['motifRejet'],
      declaredAt: json['declaredAt'] != null ? DateTime.tryParse(json['declaredAt']) : null,
      confirmedAt: json['confirmedAt'] != null ? DateTime.tryParse(json['confirmedAt']) : null,
    );
  }

  bool get isEnAttente => statut == 'EN_ATTENTE';
  bool get isConfirmee => statut == 'CONFIRMEE';
  bool get isRejetee => statut == 'REJETEE';
}

class MissionSummaryModel {
  final int totalColisLivres;
  final int totalColisEchoues;
  final double totalEspecesCollectees;
  final double montantARemettreAuxMarchands;
  final double gainsLivreur;
  final double gainsPlateforme;
  final double montantDejaVerse;
  final double soldeRestantDu;
  final List<RemiseEspecesModel> remises;
  final MissionModel? mission;

  MissionSummaryModel({
    required this.totalColisLivres,
    required this.totalColisEchoues,
    required this.totalEspecesCollectees,
    required this.montantARemettreAuxMarchands,
    required this.gainsLivreur,
    this.gainsPlateforme = 0,
    this.montantDejaVerse = 0,
    this.soldeRestantDu = 0,
    this.remises = const [],
    this.mission,
  });

  factory MissionSummaryModel.fromJson(Map<String, dynamic> json, {MissionModel? mission}) {
    final remisesJson = json['remises'] as List<dynamic>? ?? [];
    return MissionSummaryModel(
      totalColisLivres: json['totalColisLivres'] ?? 0,
      totalColisEchoues: json['totalColisEchoues'] ?? 0,
      totalEspecesCollectees: (json['totalEspecesCollectees'] ?? 0).toDouble(),
      montantARemettreAuxMarchands: (json['montantARemettreAuxMarchands'] ?? 0).toDouble(),
      gainsLivreur: (json['gainsLivreur'] ?? 0).toDouble(),
      gainsPlateforme: (json['gainsPlateforme'] ?? 0).toDouble(),
      montantDejaVerse: (json['montantDejaVerse'] ?? 0).toDouble(),
      soldeRestantDu: (json['soldeRestantDu'] ?? 0).toDouble(),
      remises: remisesJson.map((r) => RemiseEspecesModel.fromJson(r)).toList(),
      mission: mission,
    );
  }

  MissionSummaryModel copyWith({
    int? totalColisLivres,
    int? totalColisEchoues,
    double? totalEspecesCollectees,
    double? montantARemettreAuxMarchands,
    double? gainsLivreur,
    double? gainsPlateforme,
    double? montantDejaVerse,
    double? soldeRestantDu,
    List<RemiseEspecesModel>? remises,
    MissionModel? mission,
  }) {
    return MissionSummaryModel(
      totalColisLivres: totalColisLivres ?? this.totalColisLivres,
      totalColisEchoues: totalColisEchoues ?? this.totalColisEchoues,
      totalEspecesCollectees: totalEspecesCollectees ?? this.totalEspecesCollectees,
      montantARemettreAuxMarchands: montantARemettreAuxMarchands ?? this.montantARemettreAuxMarchands,
      gainsLivreur: gainsLivreur ?? this.gainsLivreur,
      gainsPlateforme: gainsPlateforme ?? this.gainsPlateforme,
      montantDejaVerse: montantDejaVerse ?? this.montantDejaVerse,
      soldeRestantDu: soldeRestantDu ?? this.soldeRestantDu,
      remises: remises ?? this.remises,
      mission: mission ?? this.mission,
    );
  }
}
