import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/models/mission_summary_model.dart';
import 'package:livrauto/core/widgets/app_button.dart';

class MissionSummaryScreen extends StatelessWidget {
  final MissionSummaryModel summary;

  const MissionSummaryScreen({Key? key, required this.summary}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Fin de la mission'),
        centerTitle: true,
        automaticallyImplyLeading: false, // Prevent going back to the in-progress mission
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.task_alt,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            const Text(
              'Mission terminée avec succès !',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            _buildStatCard(
              title: 'Livraisons',
              icon: Icons.local_shipping,
              color: Colors.blue,
              children: [
                _buildStatRow('Colis livrés', '${summary.totalColisLivres}', Colors.green),
                const Divider(),
                _buildStatRow('Colis refusés / échoués', '${summary.totalColisEchoues}', Colors.red),
              ]
            ),
            
            const SizedBox(height: 24),
            
            _buildStatCard(
              title: 'Finances',
              icon: Icons.account_balance_wallet,
              color: Colors.deepPurple,
              children: [
                _buildStatRow('Espèces collectées', '${summary.totalEspecesCollectees.toStringAsFixed(0)} F', Colors.black87),
                const Divider(),
                _buildStatRow('Vos gains', '+ ${summary.gainsLivreur.toStringAsFixed(0)} F', Colors.green, isBold: true),
                const Divider(),
                _buildStatRow('À remettre au marchand', '${summary.montantARemettreAuxMarchands.toStringAsFixed(0)} F', Colors.red, isBold: true),
              ]
            ),
            
            const SizedBox(height: 48),
            AppButton(
              label: "Retour à l'accueil",
              onPressed: () {
                Navigator.of(context).pop(); // Pops the summary screen, goes back to missions list
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({required String title, required IconData icon, required Color color, required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
