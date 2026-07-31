import 'package:flutter/material.dart';

// Clé globale pour accéder au ScaffoldMessenger (les SnackBars) depuis n'importe où, même sans BuildContext.
final GlobalKey<ScaffoldMessengerState> globalScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
