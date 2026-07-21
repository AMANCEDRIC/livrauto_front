class MissionSummaryModel {
  final int totalColisLivres;
  final int totalColisEchoues;
  final double totalEspecesCollectees;
  final double montantARemettreAuxMarchands;
  final double gainsLivreur;

  MissionSummaryModel({
    required this.totalColisLivres,
    required this.totalColisEchoues,
    required this.totalEspecesCollectees,
    required this.montantARemettreAuxMarchands,
    required this.gainsLivreur,
  });

  factory MissionSummaryModel.fromJson(Map<String, dynamic> json) {
    return MissionSummaryModel(
      totalColisLivres: json['totalColisLivres'] ?? 0,
      totalColisEchoues: json['totalColisEchoues'] ?? 0,
      totalEspecesCollectees: (json['totalEspecesCollectees'] ?? 0).toDouble(),
      montantARemettreAuxMarchands: (json['montantARemettreAuxMarchands'] ?? 0).toDouble(),
      gainsLivreur: (json['gainsLivreur'] ?? 0).toDouble(),
    );
  }
}
