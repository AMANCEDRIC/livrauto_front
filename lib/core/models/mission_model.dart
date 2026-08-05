import 'package:livrauto/core/models/user_model.dart';
import 'package:livrauto/core/models/commande_model.dart';

/// Résumé financier léger embarqué dans MissionModel pour les missions TERMINEE
class ResumeFinancierMission {
  final int colisLivres;
  final int colisEchoues;
  final double especesCollectees;
  final double aRemettreAuMarchand;
  final double gainsLivreur;
  final double gainsPlateforme;

  ResumeFinancierMission({
    required this.colisLivres,
    required this.colisEchoues,
    required this.especesCollectees,
    required this.aRemettreAuMarchand,
    required this.gainsLivreur,
    required this.gainsPlateforme,
  });

  factory ResumeFinancierMission.fromJson(Map<String, dynamic> json) {
    return ResumeFinancierMission(
      colisLivres: json['colisLivres'] ?? 0,
      colisEchoues: json['colisEchoues'] ?? 0,
      especesCollectees: (json['especesCollectees'] ?? 0).toDouble(),
      aRemettreAuMarchand: (json['aRemettreAuMarchand'] ?? 0).toDouble(),
      gainsLivreur: (json['gainsLivreur'] ?? 0).toDouble(),
      gainsPlateforme: (json['gainsPlateforme'] ?? 0).toDouble(),
    );
  }
}

class MissionModel {
  final int? id;
  final String? titre;
  final String description;
  final String? statut;
  final String? dateDepart;
  final UserModel? livreur;
  final UserModel? merchant;
  final List<CommandeModel>? commandes;
  final ResumeFinancierMission? resumeFinancier;

  MissionModel({
    this.id,
    this.titre,
    required this.description,
    this.statut,
    this.dateDepart,
    this.livreur,
    this.merchant,
    this.commandes,
    this.resumeFinancier,
  });

  MissionModel copyWith({
    int? id,
    String? titre,
    String? description,
    String? statut,
    String? dateDepart,
    UserModel? livreur,
    UserModel? merchant,
    List<CommandeModel>? commandes,
    ResumeFinancierMission? resumeFinancier,
  }) {
    return MissionModel(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      statut: statut ?? this.statut,
      dateDepart: dateDepart ?? this.dateDepart,
      livreur: livreur ?? this.livreur,
      merchant: merchant ?? this.merchant,
      commandes: commandes ?? this.commandes,
      resumeFinancier: resumeFinancier ?? this.resumeFinancier,
    );
  }

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    UserModel? parsedLivreur;
    if (json['livreur'] != null) {
      parsedLivreur = UserModel.fromJson(json['livreur']);
    }

    UserModel? parsedMerchant;
    if (json['merchant'] != null) {
      parsedMerchant = UserModel.fromJson(json['merchant']);
    }

    List<CommandeModel>? parsedCommandes;
    if (json['commandes'] != null) {
      var list = json['commandes'] as List;
      parsedCommandes = list.map((i) => CommandeModel.fromJson(i)).toList();
    }

    ResumeFinancierMission? parsedResume;
    if (json['resumeFinancier'] != null) {
      parsedResume = ResumeFinancierMission.fromJson(json['resumeFinancier']);
    }

    return MissionModel(
      id: (json['id'] as num?)?.toInt(),
      titre: json['titre'] ?? json['reference'],
      description: json['description'] ?? '',
      statut: json['statut'] is String
          ? json['statut']
          : json['statut']?.toString(),
      dateDepart: json['dateDepart'],
      livreur: parsedLivreur,
      merchant: parsedMerchant,
      commandes: parsedCommandes,
      resumeFinancier: parsedResume,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (titre != null) 'titre': titre,
      'description': description,
      if (statut != null) 'statut': statut,
      if (dateDepart != null) 'dateDepart': dateDepart,
      if (livreur != null) 'livreur': livreur!.toJson(),
      if (merchant != null) 'merchant': merchant!.toJson(),
      if (commandes != null) 'commandes': commandes!.map((e) => e.toJson()).toList(),
    };
  }
}
