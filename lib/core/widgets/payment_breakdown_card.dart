import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/utils/currency_formatter.dart';
import 'package:livrauto/core/widgets/app_card.dart';
import 'package:livrauto/core/models/commande_model.dart';

class PaymentBreakdownCard extends StatelessWidget {
  const PaymentBreakdownCard({super.key, required this.commande});

  final CommandeModel commande;

  @override
  Widget build(BuildContext context) {
    final montantColis = (commande.montantColis ?? 0.0).toInt();
    final frais = commande.fraisLivraison.toInt();
    final partPatronne = CurrencyFormatter.partPatronne(montantColis);
    final partLivreur = CurrencyFormatter.partLivreur(frais);
    final paye = commande.status == CommandeStatus.livre;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Détails du paiement',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _line('Montant colis', montantColis),
          _line('Frais livraison', frais),
          _line('Commission plateforme', CurrencyFormatter.commissionPlateforme),
          const SizedBox(height: AppSpacing.sm),

          // Total Client Container (Gray)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total payé par client',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  CurrencyFormatter.format((commande.montantTotal ?? 0.0).toInt()),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Parts Container (Light Green)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F0),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFA0F3D4).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _partRow(
                  paye ? 'Votre part reçue' : 'Votre part estimée',
                  partPatronne,
                  isPatronne: true,
                  isChecked: paye,
                ),
                const SizedBox(height: 10),
                _partRow(
                  paye ? 'Part livreur reçue' : 'Part livreur estimée',
                  partLivreur,
                  isPatronne: false,
                  isChecked: paye,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, int amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            CurrencyFormatter.format(amount),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _partRow(
    String label,
    int amount, {
    required bool isPatronne,
    required bool isChecked,
  }) {
    final Color textColor = isPatronne ? const Color(0xFF086B53) : Colors.black87;
    final FontWeight weight = isPatronne ? FontWeight.bold : FontWeight.normal;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: weight,
              color: textColor,
            ),
          ),
        ),
        Text(
          CurrencyFormatter.format(amount),
          style: TextStyle(
            fontSize: 14,
            fontWeight: isPatronne ? FontWeight.bold : FontWeight.w500,
            color: textColor,
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          isChecked ? Icons.check_circle_outlined : Icons.radio_button_unchecked,
          color: isChecked ? const Color(0xFF10B981) : Colors.grey.shade400,
          size: 16,
        ),
      ],
    );
  }
}
