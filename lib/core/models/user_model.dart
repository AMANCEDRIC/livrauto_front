class UserModel {
  final int id;
  final String nom;
  final String prenom;
  final String role;
  final String? token;
  final String? telephone;
  final String? numeroMobileMoney;
  final String? operateurMobileMoney;

  UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.role,
    this.token,
    this.telephone,
    this.numeroMobileMoney,
    this.operateurMobileMoney,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      role: json['role'] ?? '',
      token: json['token'],
      telephone: json['telephone'],
      numeroMobileMoney: json['numeroMobileMoney'],
      operateurMobileMoney: json['operateurMobileMoney'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'role': role,
      'token': token,
      'telephone': telephone,
      'numeroMobileMoney': numeroMobileMoney,
      'operateurMobileMoney': operateurMobileMoney,
    };
  }
}
