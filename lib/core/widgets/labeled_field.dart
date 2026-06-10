import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_spacing.dart';

/// Champ avec label au-dessus (Design.md — pas de floating label).
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}
