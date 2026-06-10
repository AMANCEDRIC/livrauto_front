import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/theme/app_theme.dart';
import 'package:livrauto/features/auth/data/auth_repository.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';
import 'package:livrauto/features/auth/screens/login_screen.dart';
import 'package:livrauto/features/auth/screens/register_screen.dart';
import 'package:livrauto/features/livreur/providers/mission_provider.dart';
import 'package:livrauto/features/livreur/screens/gains_screen.dart';
import 'package:livrauto/features/livreur/screens/missions_screen.dart';
import 'package:livrauto/features/livreur/screens/paiement_options_screen.dart';
import 'package:livrauto/features/paiement/providers/paiement_provider.dart';
import 'package:livrauto/features/patronne/providers/commande_provider.dart';
import 'package:livrauto/features/patronne/screens/dashboard_screen.dart';
import 'package:livrauto/features/patronne/screens/detail_commande_screen.dart';
import 'package:livrauto/features/patronne/screens/nouvelle_commande_screen.dart';
import 'package:provider/provider.dart';

class LivrautoApp extends StatelessWidget {
  const LivrautoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => CommandeProvider()),
        ChangeNotifierProvider(create: (_) => MissionProvider()),
        ChangeNotifierProvider(create: (_) => PaiementProvider()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: const _SplashGate(),
        routes: {
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.patronneDashboard: (_) => const DashboardScreen(),
          AppRoutes.patronneNouvelleCommande: (_) => const NouvelleCommandeScreen(),
          AppRoutes.patronneDetailCommande: (_) => const DetailCommandeScreen(),
          AppRoutes.livreurMissions: (_) => const MissionsScreen(),
          AppRoutes.livreurPaiementOptions: (_) => const PaiementOptionsScreen(),
          AppRoutes.livreurGains: (_) => const GainsScreen(),
        },
      ),
    );
  }
}

class _SplashGate extends StatelessWidget {
  const _SplashGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    final home = auth.role == UserRole.livreur
        ? const MissionsScreen()
        : const DashboardScreen();

    return home;
  }
}
