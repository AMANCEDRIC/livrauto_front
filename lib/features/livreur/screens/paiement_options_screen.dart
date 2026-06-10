import 'package:flutter/material.dart';
import 'package:livrauto/features/livreur/widgets/paiement_options_sheet.dart';

/// Route legacy — affiche directement le bottom sheet puis revient.
class PaiementOptionsScreen extends StatelessWidget {
  const PaiementOptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PaiementOptionsSheet.show(context).then((_) {
        if (context.mounted) Navigator.pop(context);
      });
    });
    return const Scaffold(body: SizedBox.shrink());
  }
}
