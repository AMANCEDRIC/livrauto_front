import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat('#,##0', 'fr_FR');

  /// Format app : `8 500 F` (Design.md)
  static String format(int amount) {
    return '${_formatter.format(amount).replaceAll('\u00A0', ' ')} F';
  }

  /// Page paiement client web : `8 500 F CFA`
  static String formatFull(int amount) {
    return '${_formatter.format(amount).replaceAll('\u00A0', ' ')} F CFA';
  }

  static int montantClient({required int montantColis, required int fraisLivraison}) {
    return montantColis + fraisLivraison;
  }

  /// Commission plateforme fixe (paramétrable côté backend).
  static const int commissionPlateforme = 100;
  
  // La commission entière est déduite de la part du marchand
  static int partPatronne(int montantColis) => montantColis - commissionPlateforme;

  // Le livreur gagne l'intégralité des frais de livraison
  static int partLivreur(int fraisLivraison) => fraisLivraison;
}
