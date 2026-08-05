import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/models/mission_summary_model.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/features/missions/data/mission_repository.dart';
import 'package:livrauto/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';

class MissionSummaryScreen extends StatefulWidget {
  final MissionSummaryModel summary;

  const MissionSummaryScreen({super.key, required this.summary});

  @override
  State<MissionSummaryScreen> createState() => _MissionSummaryScreenState();
}

class _MissionSummaryScreenState extends State<MissionSummaryScreen> {
  late MissionSummaryModel _summary;
  bool _isLoading = false;

  final _repo = MissionRepository(ApiService());

  @override
  void initState() {
    super.initState();
    _summary = widget.summary;
    // Si on a un missionId, on charge le résumé depuis le backend
    if (_summary.mission?.id != null) {
      _refreshFromBackend();
    }
  }

  Future<void> _refreshFromBackend() async {
    try {
      final fresh = await _repo.getResumeMission(_summary.mission!.id!);
      if (mounted) {
        setState(() {
          // On garde l'objet mission local (qui contient les commandes) 
          // et on met à jour les données financières
          _summary = fresh.copyWith(mission: _summary.mission);
        });
      }
    } catch (_) {
      // En cas d'erreur, on garde les données locales
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMerchant = context.read<AuthProvider>().isMerchant;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Résumé de mission'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshFromBackend,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ─── En-tête ─────────────────────────────────────────
              const Icon(Icons.task_alt, size: 72, color: Colors.green),
              const SizedBox(height: 12),
              const Text(
                'Mission terminée avec succès !',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              if (_summary.mission?.titre != null) ...[
                const SizedBox(height: 6),
                Text(
                  _summary.mission!.titre!,
                  style: const TextStyle(fontSize: 15, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),

              // ─── Livraisons ──────────────────────────────────────
              _buildCard(
                title: 'Livraisons',
                icon: Icons.local_shipping,
                color: Colors.blue,
                children: [
                  _buildRow('Colis livrés', '${_summary.totalColisLivres}', Colors.green),
                  const Divider(),
                  _buildRow('Colis échoués / refusés', '${_summary.totalColisEchoues}', Colors.red),
                ],
              ),

              const SizedBox(height: 16),

              // ─── Finances ────────────────────────────────────────
              _buildCard(
                title: 'Finances',
                icon: Icons.account_balance_wallet,
                color: Colors.deepPurple,
                children: [
                  _buildRow(
                    'Espèces collectées',
                    '${_summary.totalEspecesCollectees.toStringAsFixed(0)} F',
                    Colors.black87,
                  ),
                  if (_summary.gainsPlateforme > 0) ...[
                    const Divider(),
                    _buildRow(
                      'Gains plateforme (Mobile Money)',
                      '+ ${_summary.gainsPlateforme.toStringAsFixed(0)} F',
                      Colors.indigo,
                    ),
                  ],
                  const Divider(),
                  if (isMerchant) ...[
                    _buildRow(
                      'Frais de livraison (livreur)',
                      '- ${_summary.gainsLivreur.toStringAsFixed(0)} F',
                      Colors.orange,
                      isBold: true,
                    ),
                    const Divider(),
                    _buildRow(
                      'Montant à récupérer auprès du livreur',
                      '${_summary.montantARemettreAuxMarchands.toStringAsFixed(0)} F',
                      Colors.green,
                      isBold: true,
                    ),
                  ] else ...[
                    _buildRow(
                      'Vos gains (frais de livraison)',
                      '+ ${_summary.gainsLivreur.toStringAsFixed(0)} F',
                      Colors.green,
                      isBold: true,
                    ),
                    const Divider(),
                    _buildRow(
                      'À remettre au marchand',
                      '${_summary.montantARemettreAuxMarchands.toStringAsFixed(0)} F',
                      Colors.orange,
                      isBold: true,
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // ─── Solde des remises ───────────────────────────────
              if (_summary.montantARemettreAuxMarchands > 0)
                _buildRemisesSoldeCard(isMerchant),

              // ─── Détail des commandes ────────────────────────────
              if (_summary.mission?.commandes != null &&
                  _summary.mission!.commandes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildCommandesCard(),
              ],

              const SizedBox(height: 32),

              // ─── Action principale ───────────────────────────────
              AppButton(
                label: "Retour à l'accueil",
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── CARTE SOLDE DES REMISES ────────────────────────────────────────────────
  Widget _buildRemisesSoldeCard(bool isMerchant) {
    final solde = _summary.soldeRestantDu > 0
        ? _summary.soldeRestantDu
        : _summary.montantARemettreAuxMarchands - _summary.montantDejaVerse;
    final dejaVerse = _summary.montantDejaVerse;
    final total = _summary.montantARemettreAuxMarchands;
    final hasEnAttente = _summary.remises.any((r) => r.isEnAttente);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCard(
          title: 'Remises d\'espèces',
          icon: Icons.swap_horiz_rounded,
          color: Colors.teal,
          children: [
            _buildRow('Total dû au marchand', '${total.toStringAsFixed(0)} F', Colors.black87),
            if (dejaVerse > 0) ...[
              const Divider(),
              _buildRow('Déjà versé', '${dejaVerse.toStringAsFixed(0)} F', Colors.green),
            ],
            const Divider(),
            _buildRow(
              'Solde restant',
              '${solde.toStringAsFixed(0)} F',
              solde <= 0 ? Colors.green : Colors.red,
              isBold: true,
            ),
            if (solde <= 0)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 18),
                    SizedBox(width: 6),
                    Text('Compte soldé !', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),

            // Historique des remises
            if (_summary.remises.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Historique des remises', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
              const SizedBox(height: 8),
              ..._summary.remises.map((r) => _buildRemiseItem(r, isMerchant)),
            ],
          ],
        ),

        // Bouton Déclarer une remise (Livreur uniquement, si solde > 0 et pas de remise en attente)
        if (!isMerchant && solde > 0 && !hasEnAttente && _summary.mission?.id != null) ...[
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : () => _showDeclareRemiseDialog(solde),
            icon: const Icon(Icons.send_rounded),
            label: const Text('Déclarer une remise'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
        if (!isMerchant && hasEnAttente)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.hourglass_empty, color: Colors.orange, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Remise en attente de confirmation par le marchand',
                    style: TextStyle(color: Colors.orange, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRemiseItem(RemiseEspecesModel remise, bool isMerchant) {
    Color statusColor;
    IconData statusIcon;
    String statusLabel;
    switch (remise.statut) {
      case 'CONFIRMEE':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusLabel = 'Confirmée';
        break;
      case 'REJETEE':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusLabel = 'Rejetée';
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.hourglass_empty;
        statusLabel = 'En attente';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${remise.typeRemise == 'TOTALE' ? 'Versement total' : 'Versement partiel'} : ${remise.montant.toStringAsFixed(0)} F',
                style: TextStyle(fontWeight: FontWeight.w700, color: statusColor),
              ),
              Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 16),
                  const SizedBox(width: 4),
                  Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 12)),
                ],
              ),
            ],
          ),
          if (remise.notes != null) ...[
            const SizedBox(height: 4),
            Text(remise.notes!, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
          if (remise.isRejetee && remise.motifRejet != null) ...[
            const SizedBox(height: 4),
            Text('Motif : ${remise.motifRejet}', style: const TextStyle(color: Colors.red, fontSize: 12)),
          ],
          // Boutons de confirmation / rejet pour le marchand
          if (isMerchant && remise.isEnAttente && _summary.mission?.id != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : () => _rejeterRemise(remise),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Rejeter', style: TextStyle(fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _confirmerRemise(remise),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Confirmer', style: TextStyle(fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ─── DÉTAIL COMMANDES ───────────────────────────────────────────────────────
  Widget _buildCommandesCard() {
    final commandes = _summary.mission!.commandes!;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const Icon(Icons.list_alt, color: Colors.teal),
          title: Text(
            'Détail des commandes (${commandes.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          children: commandes.map((cmd) {
            final isLivree = cmd.statut == 'LIVREE' || cmd.statut == 'PAYEE';
            final isEchouee = cmd.statut == 'ECHOUEE' || cmd.statut == 'ANNULEE';
            return ListTile(
              leading: Icon(
                isLivree ? Icons.check_circle : (isEchouee ? Icons.cancel : Icons.pending),
                color: isLivree ? Colors.green : (isEchouee ? Colors.red : Colors.orange),
                size: 22,
              ),
              title: Text(
                cmd.reference ?? 'Commande #${cmd.id}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: Text(
                '${cmd.adresseLivraison}'
                '\nMontant total : ${cmd.montantTotal?.toStringAsFixed(0) ?? 0} F'
                '  |  Frais : ${cmd.fraisLivraison.toStringAsFixed(0)} F',
                style: const TextStyle(fontSize: 12),
              ),
              isThreeLine: true,
              dense: true,
            );
          }).toList(),
        ),
      ),
    );
  }

  // ─── DIALOGUES ──────────────────────────────────────────────────────────────
  void _showDeclareRemiseDialog(double soldeMax) {
    String typeRemise = 'TOTALE';
    final montantCtrl = TextEditingController(text: soldeMax.toStringAsFixed(0));
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Déclarer un versement'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Solde restant dû : ${soldeMax.toStringAsFixed(0)} F',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
                const SizedBox(height: 16),
                const Text('Type de versement', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'TOTALE', label: Text('Versement total'), icon: Icon(Icons.done_all)),
                    ButtonSegment(value: 'PARTIELLE', label: Text('Versement partiel'), icon: Icon(Icons.call_split)),
                  ],
                  selected: {typeRemise},
                  onSelectionChanged: (v) {
                    setDialogState(() {
                      typeRemise = v.first;
                      if (typeRemise == 'TOTALE') {
                        montantCtrl.text = soldeMax.toStringAsFixed(0);
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: montantCtrl,
                  keyboardType: TextInputType.number,
                  enabled: typeRemise == 'PARTIELLE',
                  decoration: InputDecoration(
                    labelText: 'Montant versé (F)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    suffixText: 'F',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: InputDecoration(
                    labelText: 'Note (optionnel)',
                    hintText: 'Ex: versé en main propre le mardi soir',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () {
                final montant = double.tryParse(montantCtrl.text.replaceAll(' ', ''));
                if (montant == null || montant <= 0) return;
                if (montant > soldeMax + 0.01) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('Le montant ne peut pas dépasser ${soldeMax.toStringAsFixed(0)} F')),
                  );
                  return;
                }
                Navigator.pop(ctx);
                _submitDeclaration(montant, typeRemise, notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim());
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              child: const Text('Déclarer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRejeterDialog(RemiseEspecesModel remise) {
    final motifCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Rejeter la remise'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Remise de ${remise.montant.toStringAsFixed(0)} F par ${remise.livreurNom ?? 'le livreur'}'),
            const SizedBox(height: 16),
            TextField(
              controller: motifCtrl,
              decoration: InputDecoration(
                labelText: 'Motif du rejet *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              if (motifCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              _submitRejet(remise, motifCtrl.text.trim());
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Confirmer le rejet'),
          ),
        ],
      ),
    );
  }

  // ─── ACTIONS API ────────────────────────────────────────────────────────────
  Future<void> _submitDeclaration(double montant, String typeRemise, String? notes) async {
    setState(() => _isLoading = true);
    try {
      await _repo.declarerRemise(_summary.mission!.id!, montant, typeRemise, notes: notes);
      await _refreshFromBackend();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Remise déclarée — en attente de confirmation du marchand'), backgroundColor: Colors.teal),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmerRemise(RemiseEspecesModel remise) async {
    setState(() => _isLoading = true);
    try {
      await _repo.confirmerRemise(_summary.mission!.id!, remise.id);
      await _refreshFromBackend();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Remise confirmée avec succès'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _rejeterRemise(RemiseEspecesModel remise) async {
    _showRejeterDialog(remise);
  }

  Future<void> _submitRejet(RemiseEspecesModel remise, String motif) async {
    setState(() => _isLoading = true);
    try {
      await _repo.rejeterRemise(_summary.mission!.id!, remise.id, motif);
      await _refreshFromBackend();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Remise rejetée'), backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── WIDGETS UTILITAIRES ────────────────────────────────────────────────────
  Widget _buildCard({required String title, required IconData icon, required Color color, required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            ]),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54))),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
