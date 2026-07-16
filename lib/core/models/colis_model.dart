class ColisModel {
  final int? id;
  final String description;
  final int quantite;
  final double? poids;
  final double valeurUnitaire;
  final String? notes;

  ColisModel({
    this.id,
    required this.description,
    required this.quantite,
    this.poids,
    required this.valeurUnitaire,
    this.notes,
  });

  factory ColisModel.fromJson(Map<String, dynamic> json) {
    return ColisModel(
      id: json['id'] as int?,
      description: json['description'] ?? '',
      quantite: json['quantite'] as int? ?? 1,
      poids: json['poids'] != null ? (json['poids'] as num).toDouble() : null,
      valeurUnitaire: json['valeurUnitaire'] != null ? (json['valeurUnitaire'] as num).toDouble() : 0.0,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'description': description,
      'quantite': quantite,
      if (poids != null) 'poids': poids,
      'valeurUnitaire': valeurUnitaire,
      if (notes != null) 'notes': notes,
    };
  }
}
