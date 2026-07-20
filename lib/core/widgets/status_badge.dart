import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_radius.dart';
import 'package:livrauto/core/theme/app_typography.dart';
import 'package:livrauto/core/models/commande_model.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final CommandeStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg, icon) = switch (status) {
      CommandeStatus.enCours => (
        'EN COURS',
        AppColors.statusEnCours,
        AppColors.statusEnCoursText,
        Icons.sync,
      ),
      CommandeStatus.enAttentePaiement => (
        'EN ATTENTE',
        AppColors.statusEnAttente,
        AppColors.statusEnAttenteText,
        Icons.hourglass_bottom,
      ),
      CommandeStatus.payee => (
        'PAYÉE',
        Colors.teal.shade50,
        Colors.teal.shade700,
        Icons.payments,
      ),
      CommandeStatus.livre => (
        'LIVRÉ',
        AppColors.statusLivre,
        AppColors.statusLivreText,
        Icons.check_circle,
      ),
      CommandeStatus.annule => (
        'ANNULÉ',
        AppColors.statusAnnule,
        AppColors.statusAnnuleText,
        Icons.cancel,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.badgeBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: fg,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.textTheme.labelMedium?.copyWith(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
