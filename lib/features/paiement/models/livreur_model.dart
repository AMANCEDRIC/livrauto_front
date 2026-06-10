class LivreurModel {
  const LivreurModel({
    required this.id,
    required this.nom,
    required this.telephone,
  });

  final String id;
  final String nom;
  final String telephone;

  factory LivreurModel.fromJson(Map<String, dynamic> json) {
    return LivreurModel(
      id: json['id'] as String,
      nom: json['nom'] as String,
      telephone: json['telephone'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'telephone': telephone,
      };
}
