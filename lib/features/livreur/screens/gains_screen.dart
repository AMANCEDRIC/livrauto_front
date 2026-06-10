import 'package:flutter/material.dart';
import 'package:livrauto/features/livreur/screens/missions_screen.dart';

/// GainsScreen redirige vers l'onglet History de MissionsScreen.
class GainsScreen extends StatelessWidget {
  const GainsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The gains view is embedded in MissionsScreen's History tab.
    // This route falls back gracefully to the MissionsScreen.
    return const MissionsScreen();
  }
}
