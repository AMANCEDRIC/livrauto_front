import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/theme/app_typography.dart';
import 'package:livrauto/core/utils/adresse_utils.dart';
import 'package:livrauto/core/utils/currency_formatter.dart';
import 'package:livrauto/core/widgets/app_card.dart';
import 'package:livrauto/core/widgets/status_badge.dart';
import 'package:livrauto/core/models/commande_model.dart';

class DeliveryCard extends StatelessWidget {
  const DeliveryCard({
    super.key,
    required this.commande,
    this.onTap,
    this.showOrderId = false,
  });

  final CommandeModel commande;
  final VoidCallback? onTap;
  final bool showOrderId;

  @override
  Widget build(BuildContext context) {
    // La date n'est pas renvoyée par l'API pour l'instant
    final timeStr = '--:--';

    final formattedId = commande.reference ?? '#LA-${9020 + (commande.id ?? 0)}';
    final clientLabel = commande.clientNom ?? (commande.clientId != null ? 'Client #${commande.clientId}' : 'Client inconnu');
    final adresse = commande.adresseLivraison.isNotEmpty ? commande.adresseLivraison : '—';

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showOrderId) ...[
                      Text(
                        formattedId,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      clientLabel,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontFamily: 'Plus Jakarta Sans',
                            color: Colors.black87,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            AdresseUtils.quartier(adresse),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(status: commande.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.access_time_outlined,
                    size: 16,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Text(
                CurrencyFormatter.format((commande.montantTotal ?? 0.0).toInt()),
                style: AppTypography.currencyDisplay,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
