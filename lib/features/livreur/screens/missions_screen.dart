import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/theme/app_typography.dart';
import 'package:livrauto/core/utils/adresse_utils.dart';
import 'package:livrauto/core/utils/currency_formatter.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/core/widgets/app_card.dart';
import 'package:livrauto/core/widgets/earnings_bar_chart.dart';
import 'package:livrauto/core/widgets/status_badge.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';
import 'package:livrauto/features/missions/providers/mission_provider.dart';
import 'package:livrauto/features/wallet/providers/wallet_provider.dart';
import 'package:livrauto/features/livreur/widgets/paiement_options_sheet.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/core/models/commande_model.dart';
import 'package:livrauto/core/models/mission_summary_model.dart';
import 'package:livrauto/features/missions/screens/mission_summary_screen.dart';
import 'package:provider/provider.dart';

class MissionsScreen extends StatefulWidget {
  const MissionsScreen({super.key});

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late TabController _gainTabController;

  @override
  void initState() {
    super.initState();
    _gainTabController = TabController(length: 3, vsync: this);
    _gainTabController.addListener(() {
      if (!_gainTabController.indexIsChanging) {
        final filters = ['jour', 'semaine', 'mois'];
        context.read<WalletProvider>().fetchSummary(filter: filters[_gainTabController.index]);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MissionProvider>().fetchMissions(false);
      context.read<WalletProvider>().fetchSummary(filter: 'jour');
    });
  }

  @override
  void dispose() {
    _gainTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MissionProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : _buildSelectedView(provider, auth),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildSelectedView(MissionProvider provider, AuthProvider auth) {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardView(provider);
      case 1:
        return _buildHistoryView(context.watch<WalletProvider>(), auth);
      case 2:
        return _buildProfileView(auth);
      default:
        return _buildDashboardView(provider);
    }
  }

  // ─── DASHBOARD (Missions) ────────────────────────────────────────────────────

  Widget _buildDashboardView(MissionProvider provider) {
    final activeMissions = provider.missions
        .where((m) => m.statut != 'ANNULEE')
        .toList();

    return RefreshIndicator(
      onRefresh: () => provider.fetchMissions(false),
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.containerMargin,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LIVR\'AUTO',
                          style: AppTypography.textTheme.labelMedium?.copyWith(
                            color: AppColors.primaryContainer,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mes missions',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildNotificationBell(),
                ],
              ),
            ),
          ),

          // Gains du jour badge
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.containerMargin,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.trending_up, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${AppStrings.gainsJour} : ${CurrencyFormatter.format(provider.gainsJour)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // Missions list
          if (activeMissions.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'Aucune mission active pour le moment.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final mission = activeMissions[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.containerMargin,
                      0,
                      AppSpacing.containerMargin,
                      AppSpacing.gutter,
                    ),
                    child: _MissionCard(mission: mission),
                  );
                },
                childCount: activeMissions.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        ],
      ),
    );
  }

  // ─── HISTORY (Gains) ─────────────────────────────────────────────────────────

  Widget _buildHistoryView(WalletProvider walletProvider, AuthProvider auth) {
    final summary = walletProvider.summary;
    final isLoading = walletProvider.isLoading;
    final isLivreur = auth.user?.role == 'LIVREUR';

    final missionProvider = context.watch<MissionProvider>();
    final completedMissions = missionProvider.missions
        .where((m) => m.statut == 'TERMINEE')
        .toList()
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));

    return RefreshIndicator(
      onRefresh: () => walletProvider.fetchSummary(),
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.containerMargin,
                vertical: AppSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LIVR\'AUTO',
                        style: AppTypography.textTheme.labelMedium?.copyWith(
                          color: AppColors.primaryContainer,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Mes gains',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Aperçu de vos revenus récents',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  _buildNotificationBell(),
                ],
              ),
            ),
          ),

          // Period Toggle Tabs (pill style)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.containerMargin,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(4),
                child: TabBar(
                  controller: _gainTabController,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.black87,
                  unselectedLabelColor: Colors.grey,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                  tabs: const [
                    Tab(text: "Aujourd'hui"),
                    Tab(text: 'Cette semaine'),
                    Tab(text: 'Ce mois'),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          if (isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (summary != null)
            // Summary Cards Row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.containerMargin,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildGainCard(
                            label: 'Paiements Plateforme (Mobile Money)',
                            amount: summary.gainsPlateforme.toInt(),
                            color: AppColors.primaryContainer,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gutter),
                    Row(
                      children: [
                        Expanded(
                          child: _buildGainCard(
                            label: 'Gains Espèces',
                            amount: summary.gainsEspeces.toInt(),
                            color: Colors.green.shade600,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutter),
                        Expanded(
                          child: _buildGainCard(
                            label: isLivreur ? 'Espèces à remettre au marchand' : 'Espèces à récupérer',
                            amount: summary.especesEnAttenteDeRemise.toInt(),
                            color: isLivreur ? Colors.red.shade600 : Colors.orange.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gutter),
                    Row(
                      children: [
                        Expanded(
                          child: _buildGainCard(
                            label: 'Livraisons Réussies',
                            amount: summary.totalLivraisons,
                            color: Colors.blue.shade600,
                            isCurrency: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          if (completedMissions.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.containerMargin, 32, AppSpacing.containerMargin, 16),
                child: Text(
                  'Historique des tournées',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final mission = completedMissions[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.containerMargin,
                      0,
                      AppSpacing.containerMargin,
                      AppSpacing.gutter,
                    ),
                    child: _MissionCard(
                      mission: mission,
                      onTapOverride: () {
                        // Compute local summary
                        int livraisonsReussies = 0;
                        int livraisonsEchouees = 0;
                        double totalEspeces = 0;
                        double gainsLivreur = 0;

                        if (mission.commandes != null) {
                          for (var c in mission.commandes!) {
                            if (c.status == CommandeStatus.livre || c.status == CommandeStatus.payee) {
                              livraisonsReussies++;
                              gainsLivreur += c.fraisLivraison;
                              if (c.paiement != null && c.paiement!['methode'] == 'ESPECES') {
                                totalEspeces += (c.montantTotal ?? 0);
                              }
                            } else if (c.statut == 'ECHOUEE' || c.status == CommandeStatus.annule) {
                              livraisonsEchouees++;
                            }
                          }
                        }

                        final summaryModel = MissionSummaryModel(
                          totalColisLivres: livraisonsReussies,
                          totalColisEchoues: livraisonsEchouees,
                          totalEspecesCollectees: totalEspeces,
                          montantARemettreAuxMarchands: totalEspeces - gainsLivreur,
                          gainsLivreur: gainsLivreur,
                        );

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MissionSummaryScreen(summary: summaryModel),
                          ),
                        );
                      },
                    ),
                  );
                },
                childCount: completedMissions.length,
              ),
            ),
          ],
          
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
    );
  }

  Widget _buildGainCard({
    required String label,
    required int amount,
    required Color color,
    bool isCurrency = true,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isCurrency ? CurrencyFormatter.format(amount) : amount.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }



  // ─── PROFILE ────────────────────────────────────────────────────────────────

  Widget _buildProfileView(AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.containerMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.secondary,
                      width: 3,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(
                      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=250&q=80',
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                Text(
                  '${auth.user?.prenom ?? ''} ${auth.user?.nom ?? ''}'.trim().isEmpty 
                      ? 'Profil' 
                      : '${auth.user?.prenom ?? ''} ${auth.user?.nom ?? ''}'.trim(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Livreur',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildInfoRow(Icons.phone_outlined, 'Téléphone', auth.user?.telephone ?? 'Non renseigné'),
          _buildInfoRow(Icons.two_wheeler_outlined, 'Véhicule', 'Véhicule (Mock)'),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              foregroundColor: Colors.red,
              elevation: 0,
              side: BorderSide(color: Colors.red.shade100, width: 1),
            ),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('SE DÉCONNECTER'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.grey.shade700, size: 20),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── SUBWIDGETS ──────────────────────────────────────────────────────────────

  Widget _buildNotificationBell() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          Icons.notifications_none_outlined,
          color: Colors.grey.shade800,
          size: 26,
        ),
        Positioned(
          right: 2,
          top: 2,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.grid_view_rounded, 'Dashboard'),
            _buildNavItem(1, Icons.history_rounded, 'History'),
            _buildNavItem(2, Icons.person_outline_rounded, 'Profile'),
          ],
        ),
      ),
    );
  }


  Widget _buildNavItem(int index, IconData icon, String label) {
    final selected = _selectedIndex == index;
    final color = selected ? AppColors.secondary : Colors.grey.shade400;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 3,
            decoration: BoxDecoration(
              color: selected ? AppColors.secondary : Colors.transparent,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(2),
                bottomRight: Radius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

// ─── MISSION STATUS BADGE ─────────────────────────────────────────────────────

class _MissionStatusBadge extends StatelessWidget {
  const _MissionStatusBadge({required this.statut});
  final String? statut;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (statut) {
      'EN_COURS' => ('EN COURS', const Color(0xFFDCFCE7), const Color(0xFF16A34A)),
      'ANNULEE' => ('ANNULÉ', const Color(0xFFFEE2E2), const Color(0xFFDC2626)),
      'TERMINEE' => ('TERMINÉ', const Color(0xFFE0E7FF), const Color(0xFF4F46E5)),
      _ => ('EN ATTENTE', const Color(0xFFFFF7ED), const Color(0xFFEA580C)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
            color: fg,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          )),
    );
  }
}

// ─── MISSION CARD ─────────────────────────────────────────────────────────────

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission, this.onTapOverride});

  final MissionModel mission;
  final VoidCallback? onTapOverride;

  @override
  Widget build(BuildContext context) {
    final timeStr = '--:--';
    final totalGain = mission.commandes?.fold(0.0, (sum, cmd) => sum + cmd.fraisLivraison) ?? 0.0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: client name + status badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Delivery icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  color: AppColors.secondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.titre ?? mission.description,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (mission.merchant != null)
                      Row(
                        children: [
                          Icon(Icons.storefront_outlined, size: 14, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${mission.merchant!.prenom} ${mission.merchant!.nom}'.trim(),
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 2),
                    Text(
                      '${mission.commandes?.length ?? 0} commande${(mission.commandes?.length ?? 0) > 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              _MissionStatusBadge(statut: mission.statut),
            ],
          ),
          const SizedBox(height: 12),

          // Gain amount + time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.access_time_outlined, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    timeStr,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                  ),
                ],
              ),
              Text(
                '+${CurrencyFormatter.format(totalGain.toInt())}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),

          // CTA button if not done
          if (mission.statut != 'ANNULEE') ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: mission.statut == 'TERMINEE' ? 'Voir le résumé' : 'Voir les détails',
              onPressed: onTapOverride ?? () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.livreurDetailMission,
                  arguments: mission.id,
                ).then((_) {
                  if (context.mounted) {
                    context.read<MissionProvider>().fetchMissions(false);
                  }
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}
