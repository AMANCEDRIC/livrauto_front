import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/globals.dart';
import 'package:livrauto/core/theme/app_theme.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';
import 'package:livrauto/features/auth/screens/login_screen.dart';
import 'package:livrauto/features/auth/screens/register_screen.dart';
import 'package:livrauto/features/auth/screens/forgot_password_screen.dart';
import 'package:livrauto/features/auth/screens/reset_password_screen.dart';
import 'package:livrauto/features/auth/screens/complete_profile_screen.dart';
import 'package:livrauto/features/missions/providers/mission_provider.dart';
import 'package:livrauto/features/livreur/screens/gains_screen.dart';
import 'package:livrauto/features/livreur/screens/missions_screen.dart';
import 'package:livrauto/features/livreur/screens/detail_mission_livreur_screen.dart';
import 'package:livrauto/features/livreur/screens/paiement_options_screen.dart';
import 'package:livrauto/features/paiement/providers/paiement_provider.dart';
import 'package:livrauto/features/commandes/providers/commande_provider.dart';
import 'package:livrauto/features/patronne/screens/dashboard_screen.dart';
import 'package:livrauto/features/patronne/screens/detail_commande_screen.dart';
import 'package:livrauto/features/patronne/screens/nouvelle_commande_screen.dart';
import 'package:livrauto/features/patronne/screens/nouvelle_mission_screen.dart';
import 'package:livrauto/features/patronne/screens/detail_tournee_screen.dart';
import 'package:livrauto/features/missions/screens/mission_summary_screen.dart';
import 'package:livrauto/features/wallet/providers/wallet_provider.dart';
import 'package:livrauto/features/notifications/providers/notification_provider.dart';
import 'package:livrauto/features/notifications/screens/notifications_screen.dart';
import 'package:livrauto/core/models/mission_summary_model.dart';
import 'package:livrauto/features/splash/screens/splash_screen.dart';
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
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        scaffoldMessengerKey: globalScaffoldMessengerKey,
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
        routes: {
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
          AppRoutes.resetPassword: (_) => const ResetPasswordScreen(),
          AppRoutes.completeProfile: (_) => const CompleteProfileScreen(),
          AppRoutes.patronneDashboard: (_) => const DashboardScreen(),
          AppRoutes.patronneNouvelleCommande: (_) => const NouvelleCommandeScreen(),
          AppRoutes.patronneNouvelleMission: (_) => const NouvelleMissionScreen(),
          AppRoutes.patronneDetailTournee: (context) {
            final args = ModalRoute.of(context)?.settings.arguments;
            debugPrint('[App] patronneDetailTournee args: $args (type: ${args?.runtimeType})');
            final id = args is int ? args : (args is num ? args.toInt() : null);
            debugPrint('[App] patronneDetailTournee resolved id: $id');
            if (id == null || id == 0) {
              // Safety: go back if no valid id
              return const Scaffold(
                body: Center(child: Text('Mission introuvable', style: TextStyle(color: Colors.red))),
              );
            }
            return DetailTourneeScreen(missionId: id);
          },
          AppRoutes.patronneDetailCommande: (_) => const DetailCommandeScreen(),
          AppRoutes.livreurMissions: (_) => const MissionsScreen(),
          AppRoutes.livreurDetailMission: (context) {
            final args = ModalRoute.of(context)?.settings.arguments;
            final id = args is int ? args : (args is num ? args.toInt() : null);
            if (id == null || id == 0) {
              return const Scaffold(
                body: Center(child: Text('Mission introuvable', style: TextStyle(color: Colors.red))),
              );
            }
            return DetailMissionLivreurScreen(missionId: id);
          },
          AppRoutes.missionSummary: (context) {
            final args = ModalRoute.of(context)?.settings.arguments as MissionSummaryModel?;
            if (args == null) return const Scaffold(body: Center(child: Text('Erreur')));
            return MissionSummaryScreen(summary: args);
          },
          AppRoutes.livreurPaiementOptions: (_) => const PaiementOptionsScreen(),
          AppRoutes.livreurGains: (_) => const GainsScreen(),
          AppRoutes.notifications: (_) => const NotificationsScreen(),
        },
      ),
    );
  }
}
