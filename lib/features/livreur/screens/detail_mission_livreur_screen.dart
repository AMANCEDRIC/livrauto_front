import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/core/widgets/delivery_card.dart';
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
  MissionModel? _mission;
  List<CommandeModel> _commandes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = MissionRepository(ApiService());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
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
    // action can be 'en-cours' or 'livrer'
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator()),
      );
      
      final apiService = ApiService();
      await apiService.put('/api/commandes/$commandeId/$action');
      
      if (context.mounted) {
        Navigator.pop(context); // close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(action == 'livrer' ? 'Commande livrée ! Lien de paiement envoyé.' : 'Statut mis à jour.')),
        );
        _loadData();
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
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
                                        await ApiService().put('/api/missions/${mission.id}/terminer');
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
                                  if ((cmd.status == CommandeStatus.enAttentePaiement || cmd.statut == 'CREEE') && mission.statut == 'EN_COURS')
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.secondary,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                          onPressed: () => _updateCommandeStatus(cmd.id!, 'en-cours'),
                                          child: const Text('Je suis en route'),
                                        ),
                                      ),
                                    ),
                                  if (cmd.status == CommandeStatus.enCours)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primaryContainer,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                          onPressed: () => _updateCommandeStatus(cmd.id!, 'livrer'),
                                          child: const Text('Livrée & Envoyer le lien'),
                                        ),
                                      ),
                                    ),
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
}
