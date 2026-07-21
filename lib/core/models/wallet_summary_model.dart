class WalletSummaryModel {
  final double gainsPlateforme;
  final double gainsEspeces;
  final double especesEnAttenteDeRemise;
  final int totalLivraisons;

  WalletSummaryModel({
    required this.gainsPlateforme,
    required this.gainsEspeces,
    required this.especesEnAttenteDeRemise,
    required this.totalLivraisons,
  });

  factory WalletSummaryModel.fromJson(Map<String, dynamic> json) {
    return WalletSummaryModel(
      gainsPlateforme: (json['gainsPlateforme'] ?? 0).toDouble(),
      gainsEspeces: (json['gainsEspeces'] ?? 0).toDouble(),
      especesEnAttenteDeRemise: (json['especesEnAttenteDeRemise'] ?? 0).toDouble(),
      totalLivraisons: json['totalLivraisons'] ?? 0,
    );
  }
}
