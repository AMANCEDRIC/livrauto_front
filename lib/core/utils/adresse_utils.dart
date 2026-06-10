abstract final class AdresseUtils {
  /// Extrait le quartier (ex. "Yopougon" depuis "Yopougon, Abidjan" ou "Cocody, Abidjan").
  static String quartier(String adresse) {
    final parts = adresse.split(',');
    return parts.first.trim();
  }

  static String clientAvecQuartier(String nom, String adresse) {
    return '$nom — ${quartier(adresse)}';
  }
}
