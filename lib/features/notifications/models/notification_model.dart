class NotificationModel {
  final int? id;
  final String titre;
  final String message;
  final String? statut;
  final String? dateCreation;

  NotificationModel({
    this.id,
    required this.titre,
    required this.message,
    this.statut,
    this.dateCreation,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      titre: json['titre'] ?? '',
      message: json['message'] ?? '',
      statut: json['statut'],
      dateCreation: json['createdAt'] ?? json['dateCreation'],
    );
  }
}