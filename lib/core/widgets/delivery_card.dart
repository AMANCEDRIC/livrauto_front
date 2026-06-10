import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/theme/app_typography.dart';
import 'package:livrauto/core/utils/adresse_utils.dart';
import 'package:livrauto/core/utils/currency_formatter.dart';
import 'package:livrauto/core/widgets/app_card.dart';
import 'package:livrauto/core/widgets/status_badge.dart';
import 'package:livrauto/features/paiement/models/commande_model.dart';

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
    final timeStr = (commande.status == CommandeStatus.enAttentePaiement || commande.createdAt == null)
        ? '--:--'
        : DateFormat('HH:mm').format(commande.createdAt!);

    final formattedId = commande.id.startsWith('cmd_') && !commande.id.startsWith('cmd_demo_')
        ? '#LA-${9020 + int.parse(commande.id.replaceAll('cmd_', ''))}'
        : '#${commande.id.toUpperCase()}';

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
                      commande.clientNom,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AdresseUtils.quartier(commande.adresse),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontFamily: 'Plus Jakarta Sans',
                            color: Colors.black87,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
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
                CurrencyFormatter.format(commande.montantClient),
                style: AppTypography.currencyDisplay,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
