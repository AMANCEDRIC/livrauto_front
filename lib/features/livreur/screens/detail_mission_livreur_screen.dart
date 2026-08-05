import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/core/widgets/delivery_card.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:livrauto/features/livreur/data/paiement_repository.dart';
import 'package:livrauto/features/livreur/providers/paiement_provider.dart';
import 'package:livrauto/features/missions/providers/mission_provider.dart';
import 'package:livrauto/features/missions/data/mission_repository.dart';
import 'package:livrauto/services/api_service.dart';
import 'package:provider/provider.dart';

class DetailMissionLivreurScreen extends StatefulWidget {
  final int missionId;
  const DetailMissionLivreurScreen({super.key, required this.missionId});

  @override
  State<DetailMissionLivreurScreen> createState() => _DetailMissionLivreurScreenState();
}

class _DetailMissionLivreurScreenState extends State<DetailMissionLivreurScreen> {
  late final MissionRepository _repository;
  late final PaiementProvider _paiementProvider;
  MissionModel? _mission;
  List<CommandeModel> _commandes = [];
  bool _isLoading = true;
  String? _error;
  // Tracks which commandes have a generated payment link
  final Map<int, PaiementModel?> _paiementsLocaux = {};

  @override
  void initState() {
    super.initState();
    _repository = MissionRepository(ApiService());
    _paiementProvider = PaiementProvider();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _paiementProvider.dispose();
    super.dispose();
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return '';
    try {
      final parsed = DateTime.tryParse(dateStr);
      if (parsed != null) {
        return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(parsed);
      }
    } catch (e) {
      debugPrint('Error formatting date: $e');
    }
    return dateStr;
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final missionData = await _repository.getMissionDetails(widget.missionId);
      final cmds = await _repository.getMissionCommandes(widget.missionId);
      
      setState(() {
        _mission = missionData;
        _commandes = cmds;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateCommandeStatus(int commandeId, String action) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator()),
      );
      final apiService = ApiService();
      await apiService.put('/api/commandes/$commandeId/$action');
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(action == 'livrer' ? 'Commande livrée !' : 'Statut mis à jour.')),
        );
        _loadData();
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _genererLienPaiement(CommandeModel cmd) async {
    final paiement = await _paiementProvider.genererLien(cmd.id!);
    if (paiement != null) {
      setState(() => _paiementsLocaux[cmd.id!] = paiement);
      // Démarrer le polling avec le lienToken sécurisé
      final token = paiement.lienToken ?? paiement.reference;
      _paiementProvider.demarrerPolling(cmd.id!, token, onPaiementConfirme: () {
        if (mounted) {
          setState(() {
            _paiementsLocaux[cmd.id!] = _paiementProvider.getPaiement(cmd.id!);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Paiement confirmé ! Les fonds ont été répartis.'),
              backgroundColor: Colors.green,
            ),
          );
          _loadData();
        }
      });
    } else if (_paiementProvider.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_paiementProvider.error!), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final missionProvider = context.watch<MissionProvider>();
    final MissionModel mission = _mission ?? missionProvider.missions.firstWhere(
      (m) => m.id == widget.missionId,
      orElse: () => MissionModel(id: widget.missionId, titre: 'Mission', description: '', statut: 'ASSIGNEE'),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          mission.titre ?? 'Détails Mission',
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          )
        ],
      ),
      body: _isLoading && _mission == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.containerMargin),
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Statut: ${mission.statut ?? 'ASSIGNEE'}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: mission.statut == 'EN_COURS' ? Colors.blue : (mission.statut == 'TERMINEE' ? Colors.green : Colors.orange),
                                    ),
                                  ),
                                  if (mission.dateDepart != null && mission.dateDepart?.isNotEmpty == true)
                                    Text(
                                      _formatDate(mission.dateDepart),
                                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Description',
                                style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                mission.description.isNotEmpty ? mission.description : 'Aucune description',
                                style: const TextStyle(fontSize: 14, color: Colors.black87),
                              ),
                              const Divider(height: 24),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Marchand',
                                    style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    mission.merchant != null
                                        ? '${mission.merchant?.prenom ?? ''} ${mission.merchant?.nom ?? ''}'
                                            '${mission.merchant?.telephone != null ? ' (${mission.merchant?.telephone})' : ''}'
                                        : 'Information non disponible',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              if (mission.statut == 'ASSIGNEE') ...[
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: AppButton(
                                    label: 'Démarrer la tournée',
                                    onPressed: () async {
                                      try {
                                        showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (ctx) => const Center(child: CircularProgressIndicator()),
                                        );
                                        await ApiService().put('/api/missions/${mission.id}/demarrer');
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          _loadData();
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
                                        }
                                      }
                                    },
                                  ),
                                )
                              ],
                              if (mission.statut == 'EN_COURS') ...[
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: AppButton(
                                    label: 'Terminer la tournée',
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () async {
                                      try {
                                        showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (ctx) => const Center(child: CircularProgressIndicator()),
                                        );
                                        final missionProvider = context.read<MissionProvider>();
                                        final summary = await missionProvider.terminerMission(mission.id!);
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          if (summary != null) {
                                            Navigator.of(context).pushReplacementNamed(
                                              AppRoutes.missionSummary,
                                              arguments: summary,
                                            );
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(missionProvider.error ?? 'Erreur')));
                                          }
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
                                        }
                                      }
                                    },
                                  ),
                                )
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.containerMargin),
                      child: Text(
                        'Commandes à livrer',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  if (_isLoading)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    )
                  else if (_error != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Column(
                            children: [
                              Text('Erreur: $_error', style: const TextStyle(color: Colors.red)),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _loadData,
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (_commandes.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 48, horizontal: 16),
                        child: Center(
                          child: Text(
                            'Aucune commande dans cette tournée.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerMargin),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final cmd = _commandes[index];
                            final paiement = _paiementsLocaux[cmd.id];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.gutter),
                              child: Column(
                                children: [
                                  DeliveryCard(
                                    commande: cmd,
                                    showOrderId: true,
                                    onTap: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRoutes.patronneDetailCommande,
                                        arguments: cmd.id,
                                      ).then((_) => _loadData());
                                    },
                                  ),
                                  // ── Boutons d'action selon le statut ────────
                                  if (mission.statut == 'EN_COURS' && (cmd.statut == 'CREEE' || cmd.status == CommandeStatus.enAttentePaiement || cmd.status == CommandeStatus.enCours))
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          icon: const Icon(Icons.settings, size: 18),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AppColors.primary,
                                            side: const BorderSide(color: AppColors.primary),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                          onPressed: () => _showActionSheet(context, cmd, paiement, mission),
                                          label: const Text('Gérer la commande'),
                                        ),
                                      ),
                                    ),
                                  // ── Affichage du lien généré ─────────────────
                                  if (paiement != null && !paiement.estPaye)
                                    _buildLienPaiementCard(paiement),
                                  if (paiement != null && paiement.estPaye)
                                    _buildPaiementConfirmeCard(paiement),
                                ],
                              ),
                            );
                          },
                          childCount: _commandes.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }


  void _showActionSheet(BuildContext context, CommandeModel cmd, PaiementModel? paiement, MissionModel mission) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Actions sur la commande',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if ((cmd.status == CommandeStatus.enAttentePaiement || cmd.statut == 'CREEE') && mission.statut == 'EN_COURS')
                  _buildActionOption(
                    icon: Icons.directions_bike,
                    title: 'Je suis en route',
                    subtitle: 'Indiquer au client que vous êtes en chemin',
                    iconColor: Colors.blue,
                    onTap: () {
                      Navigator.pop(ctx);
                      _updateCommandeStatus(cmd.id!, 'en-cours');
                    },
                  ),
                if (cmd.status == CommandeStatus.enCours && paiement == null) ...[
                  _buildActionOption(
                    icon: Icons.money,
                    title: 'Paiement en espèces',
                    subtitle: 'Le client paie en espèces à la livraison',
                    iconColor: Colors.green,
                    onTap: () async {
                      Navigator.pop(ctx);
                      final success = await _paiementProvider.declarerPaiementEspeces(cmd.id!);
                      if (success) {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Paiement en espèces enregistré'), backgroundColor: Colors.green));
                        _loadData();
                      } else {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_paiementProvider.error ?? 'Erreur'), backgroundColor: Colors.red));
                      }
                    },
                  ),
                  _buildActionOption(
                    icon: Icons.link,
                    title: 'Lien de paiement',
                    subtitle: 'Envoyé par WhatsApp/SMS, le client paie en ligne',
                    iconColor: Colors.blue,
                    onTap: () {
                      Navigator.pop(ctx);
                      _genererLienPaiement(cmd);
                    },
                  ),
                ],
                if ((cmd.status == CommandeStatus.enAttentePaiement || cmd.status == CommandeStatus.enCours || cmd.statut == 'CREEE') && mission.statut == 'EN_COURS')
                  _buildActionOption(
                    icon: Icons.cancel,
                    title: 'Colis refusé',
                    subtitle: 'Marquer la commande comme échouée',
                    iconColor: Colors.red,
                    onTap: () async {
                      Navigator.pop(ctx);
                      final provider = context.read<MissionProvider>();
                      final updated = await provider.marquerCommandeEchouee(mission.id!, cmd.id!);
                      if (updated != null) {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Colis refusé enregistré'), backgroundColor: Colors.red));
                        _loadData();
                      } else {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error ?? 'Erreur')));
                      }
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = Colors.blue,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLienPaiementCard(PaiementModel paiement) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.hourglass_top, color: Colors.orange, size: 16),
              const SizedBox(width: 6),
              Text(
                'En attente de paiement',
                style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            paiement.lienPaiement ?? '',
            style: const TextStyle(fontSize: 11, color: Colors.black54),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copier'),
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: paiement.lienPaiement ?? ''));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lien copié !'), duration: Duration(seconds: 2)),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.chat, size: 16, color: Colors.green),
                  label: const Text('WhatsApp', style: TextStyle(color: Colors.green, fontSize: 12)),
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, side: const BorderSide(color: Colors.green)),
                  onPressed: () async {
                    final message = "Bonjour, voici votre lien de paiement pour la livraison Livrauto : ${paiement.lienPaiement}";
                    final url = Uri.parse("whatsapp://send?text=${Uri.encodeComponent(message)}");
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir WhatsApp')));
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.sms, size: 16, color: Colors.blue),
                  label: const Text('SMS', style: TextStyle(color: Colors.blue, fontSize: 12)),
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, side: const BorderSide(color: Colors.blue)),
                  onPressed: () async {
                    final message = "Bonjour, voici votre lien de paiement pour la livraison Livrauto : ${paiement.lienPaiement}";
                    final url = Uri.parse("sms:?body=${Uri.encodeComponent(message)}");
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir les SMS')));
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${paiement.montantTotal.toStringAsFixed(0)} F',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaiementConfirmeCard(PaiementModel paiement) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 16),
              SizedBox(width: 6),
              Text('Paiement confirmé !', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _repartitionItem('Marchande', paiement.montantMarchand),
              _repartitionItem('Vous', paiement.montantLivreur),
              _repartitionItem('Plateforme', paiement.montantPlateforme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _repartitionItem(String label, double montant) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text('${montant.toStringAsFixed(0)} F', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}
