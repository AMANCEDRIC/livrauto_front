import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/theme/app_typography.dart';
import 'package:livrauto/core/widgets/app_card.dart';

class SummaryStatCard extends StatelessWidget {
  const SummaryStatCard({
    super.key,
    required this.title,
    required this.value,
    this.compact = false,
  });

  final String title;
  final String value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: compact ? AppSpacing.xs : AppSpacing.sm),
            Text(
              value,
              style: compact
                  ? AppTypography.currencyDisplay.copyWith(fontSize: 16)
                  : AppTypography.currencyDisplay,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
