import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/widgets/app_card.dart';
import 'package:livrauto/core/models/commande_model.dart';

class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.commande});

  final CommandeModel commande;

  int get _activeIndex => switch (commande.status) {
        CommandeStatus.enCours => 0,
        CommandeStatus.enAttentePaiement => 1,
        CommandeStatus.payee => 2,
        CommandeStatus.livre => 3,
        CommandeStatus.annule => 0,
      };

  static const _steps = [
    'Commande créée',
    'En cours de livraison',
    'Livré',
    'Terminé',
  ];

  @override
  Widget build(BuildContext context) {
    // L'API ne renvoie pas de date pour l'instant
    final times = List.filled(4, '--:--');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suivi de commande',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _steps.length,
            itemBuilder: (context, i) {
              final done = i <= _activeIndex;
              final active = i == _activeIndex;
              final isLast = i == _steps.length - 1;

              final timeStr = done ? times[i] : '--:--';

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: done ? const Color(0xFF10B981) : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: done ? Colors.white : Colors.transparent,
                          size: 14,
                        ),
                      ),
                      if (!isLast)
                        Container(
                          width: 3,
                          height: 38,
                          color: done && (i < _activeIndex)
                              ? const Color(0xFF10B981)
                              : Colors.grey.shade200,
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _steps[i],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: active || done ? FontWeight.bold : FontWeight.w500,
                            color: done
                                ? (i == 3 ? const Color(0xFF086B53) : Colors.black87)
                                : Colors.grey.shade400,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          timeStr,
                          style: TextStyle(
                            fontSize: 12,
                            color: done ? Colors.grey.shade500 : Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
