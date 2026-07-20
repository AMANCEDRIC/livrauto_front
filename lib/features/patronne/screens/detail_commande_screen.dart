import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/core/widgets/app_card.dart';
import 'package:livrauto/core/widgets/order_timeline.dart';
import 'package:livrauto/core/widgets/payment_breakdown_card.dart';
import 'package:livrauto/core/widgets/status_badge.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/features/commandes/providers/commande_provider.dart';
import 'package:livrauto/features/missions/providers/mission_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailCommandeScreen extends StatelessWidget {
  const DetailCommandeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final commandeId = args is num ? args.toInt() : 0;
    CommandeModel? cmd = context.watch<CommandeProvider>().findById(commandeId);
    if (cmd == null) {
      final missions = context.read<MissionProvider>().missions;
      for (final m in missions) {
        final found = (m.commandes ?? []).where((c) => c.id == commandeId).toList();
        if (found.isNotEmpty) {
          cmd = found.first;
          break;
        }
      }
    }

    if (cmd == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.voirDetail)),
        body: const Center(child: Text('Commande introuvable')),
      );
    }

    final showRenvoyer = cmd.status == CommandeStatus.enCours ||
        cmd.status == CommandeStatus.enAttentePaiement;
        
    final estPayeEspeces = cmd.status == CommandeStatus.payee && cmd.paiement?['operateur'] == 'ESPECES';

    final formattedId = 'LA-${9020 + (cmd.id ?? 0)}';

    // La date n'est pas fournie par le back pour l'instant
    final dateStr = 'Aujourd\'hui, --:--';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'LIVR\'AUTO',
          style: TextStyle(
            color: AppColors.primaryContainer,
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.containerMargin),
        children: [
          // Commande Title & Badge Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Commande #$formattedId',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
              ),
              StatusBadge(status: cmd.status),
            ],
          ),
          const SizedBox(height: 4),
          // Subtitle Date/Time
          Text(
            dateStr,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          // Client Info Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8F0FE),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        color: AppColors.primaryContainer,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Client',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          cmd.clientNom?.isNotEmpty == true ? cmd.clientNom! : 'Client #${cmd.clientId ?? 'Inconnu'}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      color: Colors.grey.shade500,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      cmd.clientTelephone?.isNotEmpty == true ? cmd.clientTelephone! : 'Téléphone inconnu',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: Colors.grey.shade500,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        cmd.adresseLivraison,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gutter),

          // Order Timeline (Suivi)
          OrderTimeline(commande: cmd),
          const SizedBox(height: AppSpacing.gutter),

          // Payment Breakdown Details
          PaymentBreakdownCard(commande: cmd),

          // Optional Re-send Payment Link Button
          if (showRenvoyer && cmd.lienPaiement != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Envoyer le lien via WhatsApp',
              variant: AppButtonVariant.primary,
              onPressed: () async {
                final message = "Bonjour, voici votre lien de paiement Livrauto : ${cmd!.lienPaiement}";
                final url = Uri.parse("whatsapp://send?text=${Uri.encodeComponent(message)}");
                if (await canLaunchUrl(url)) {
                  await launchUrl(url);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir WhatsApp')));
                }
              },
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Envoyer le lien via SMS',
              variant: AppButtonVariant.secondary,
              onPressed: () async {
                final message = "Bonjour, voici votre lien de paiement Livrauto : ${cmd!.lienPaiement}";
                final url = Uri.parse("sms:?body=${Uri.encodeComponent(message)}");
                if (await canLaunchUrl(url)) {
                  await launchUrl(url);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir les SMS')));
                }
              },
            ),
          ],
          
          if (estPayeEspeces) ...[
             const SizedBox(height: AppSpacing.lg),
             Container(
               padding: const EdgeInsets.all(12),
               decoration: BoxDecoration(
                 color: Colors.green.shade50,
                 borderRadius: BorderRadius.circular(8),
                 border: Border.all(color: Colors.green.shade200)
               ),
               child: const Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   Icon(Icons.check_circle, color: Colors.green),
                   SizedBox(width: 8),
                   Text('Payé en espèces au livreur', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                 ]
               )
             )
          ]
        ],
      ),
    );
  }
}
