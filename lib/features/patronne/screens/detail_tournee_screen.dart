import 'package:flutter/foundation.dart';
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
import 'package:intl_phone_field/intl_phone_field.dart';

class DetailTourneeScreen extends StatefulWidget {
  final int missionId;
  const DetailTourneeScreen({super.key, required this.missionId});

  @override
  State<DetailTourneeScreen> createState() => _DetailTourneeScreenState();
}

class _DetailTourneeScreenState extends State<DetailTourneeScreen> {
  late final MissionRepository _repository;
  MissionModel? _mission;
  List<CommandeModel> _commandes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    debugPrint('[DetailTournee] initState: missionId=${widget.missionId}');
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
    debugPrint('[DetailTournee] _loadData: missionId=${widget.missionId}');
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      debugPrint('[DetailTournee] fetching mission details...');
      final missionData = await _repository.getMissionDetails(widget.missionId);
      debugPrint('[DetailTournee] mission loaded: id=${missionData.id}, titre=${missionData.titre}, commandes_in_model=${missionData.commandes?.length}');
      
      debugPrint('[DetailTournee] fetching commandes...');
      final cmds = await _repository.getMissionCommandes(widget.missionId);
      debugPrint('[DetailTournee] commandes loaded: count=${cmds.length}');
      for (final cmd in cmds) {
        debugPrint('[DetailTournee] cmd: id=${cmd.id}, ref=${cmd.reference}, client=${cmd.clientNom}, adresse=${cmd.adresseLivraison}');
      }
      
      setState(() {
        _mission = missionData;
        _commandes = cmds;
      });
    } catch (e) {
      debugPrint('[DetailTournee] _loadData error: $e');
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showAssignLivreurDialog(BuildContext context, MissionModel mission) async {
    final provider = context.read<MissionProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final livreurs = await provider.fetchMesLivreurs();

    if (context.mounted) Navigator.pop(context); // dismiss loading
    if (!context.mounted) return;

    final phoneController = TextEditingController();
    String completePhoneNumber = '';
    final formKey = GlobalKey<FormState>();
    int? selectedLivreurId = livreurs.isEmpty ? -1 : null;
    bool isNewLivreur = livreurs.isEmpty;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateSB) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Assigner un livreur'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (livreurs.isNotEmpty) ...[
                      const Text(
                        'Choisissez un livreur existant ou invitez-en un nouveau.',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int?>(
                        decoration: const InputDecoration(
                          labelText: 'Livreur',
                          border: OutlineInputBorder(),
                        ),
                        value: selectedLivreurId,
                        isExpanded: true,
                        items: [
                          ...livreurs.map((l) => DropdownMenuItem<int?>(
                                value: l['id'],
                                child: Text('${l['prenom'] ?? ''} ${l['nom'] ?? ''} - ${l['telephone']}'),
                              )),
                          const DropdownMenuItem<int?>(
                            value: -1,
                            child: Text('+ Nouveau livreur',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                          ),
                        ],
                        onChanged: (val) {
                          setStateSB(() {
                            selectedLivreurId = val;
                            isNewLivreur = (val == -1);
                          });
                        },
                        validator: (v) => v == null ? 'Veuillez choisir une option' : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (isNewLivreur) ...[
                      const Text(
                        'Entrez le numéro de téléphone du livreur. Une invitation lui sera envoyée.',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      IntlPhoneField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        initialCountryCode: 'CI',
                        disableLengthCheck: true,
                        invalidNumberMessage: 'Numéro invalide',
                        decoration: const InputDecoration(
                          labelText: 'Téléphone du livreur',
                          hintText: 'Ex: 07 07 07 07 07',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (phone) {
                          completePhoneNumber = phone.completeNumber;
                        },
                      ),
                    ]
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.pop(ctx);

                    MissionModel? updatedMission;
                    if (isNewLivreur) {
                      final phoneToSubmit = completePhoneNumber.isNotEmpty 
                          ? completePhoneNumber 
                          : phoneController.text.trim();
                      updatedMission = await provider.assignLivreurByTelephone(
                        widget.missionId,
                        phoneToSubmit,
                      );
                    } else {
                      updatedMission = await provider.assignLivreurById(
                        widget.missionId,
                        selectedLivreurId!,
                      );
                    }

                    if (context.mounted) {
                      if (updatedMission != null) {
                        debugPrint('====== UPDATED MISSION LOG ======');
                        debugPrint('Statut: ${updatedMission.statut}');
                        debugPrint('Livreur: ${updatedMission.livreur?.nom}');
                        debugPrint('=================================');
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Livreur assigné avec succès !')),
                        );
                        // Update UI immediately with the returned mission
                        setState(() { _mission = updatedMission; });
                        _loadData(); // To fetch updated commandes if necessary
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(provider.error ?? 'Erreur lors de l\'assignation')),
                        );
                      }
                    }
                  },
                  child: const Text('Assigner', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final missionProvider = context.watch<MissionProvider>();
    final MissionModel mission = _mission ?? missionProvider.missions.firstWhere(
      (m) => m.id == widget.missionId,
      orElse: () => MissionModel(id: widget.missionId, titre: 'Tournée', description: '', statut: 'CREEE'),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          mission.titre ?? 'Détails Tournée',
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
                                    'Statut: ${mission.statut ?? 'CREEE'}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: mission.statut == 'ASSIGNEE' ? Colors.green : Colors.orange,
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Livreur assigné',
                                          style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          mission.livreur != null
                                              ? '${mission.livreur?.prenom ?? ''} ${mission.livreur?.nom ?? ''}'
                                                  '${mission.livreur?.telephone != null ? ' (${mission.livreur?.telephone})' : ''}'
                                              : 'Aucun livreur assigné',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: mission.livreur != null ? Colors.black87 : Colors.red.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => _showAssignLivreurDialog(context, mission),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.person_add_alt_1, size: 18, color: AppColors.secondary),
                                          const SizedBox(width: 6),
                                          Text(
                                            mission.livreur != null ? 'Changer' : 'Assigner',
                                            style: const TextStyle(fontSize: 13, color: AppColors.secondary, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerMargin),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Commandes associées',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.patronneNouvelleCommande,
                                arguments: widget.missionId,
                              ).then((_) => _loadData());
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_shopping_cart, size: 18, color: Colors.white),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Ajouter',
                                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
                            'Aucune commande dans cette tournée.\nCliquez sur "+ Commande" pour en ajouter une.',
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
                              child: DeliveryCard(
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
