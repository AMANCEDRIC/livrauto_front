import 'package:livrauto/core/models/user_model.dart';
import 'package:livrauto/core/models/commande_model.dart';

class MissionModel {
  final int? id;
  final String? titre;
  final String description;
  final String? statut;
  final String? dateDepart;
  final UserModel? livreur;
  final UserModel? merchant;
  final List<CommandeModel>? commandes;

  MissionModel({
    this.id,
    this.titre,
    required this.description,
    this.statut,
    this.dateDepart,
    this.livreur,
    this.merchant,
    this.commandes,
  });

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
