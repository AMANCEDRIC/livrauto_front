import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/theme/app_typography.dart';
import 'package:livrauto/core/utils/currency_formatter.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';
import 'package:livrauto/features/commandes/providers/commande_provider.dart';
import 'package:livrauto/features/missions/providers/mission_provider.dart';
import 'package:livrauto/features/wallet/providers/wallet_provider.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:livrauto/core/models/mission_summary_model.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _showAllMissions = false;
  late TabController _walletTabController;

  @override
  void initState() {
    super.initState();
    _walletTabController = TabController(length: 3, vsync: this);
    _walletTabController.addListener(() {
      if (!_walletTabController.indexIsChanging) {
        final filter = switch (_walletTabController.index) {
          0 => 'jour',
          1 => 'semaine',
          2 => 'mois',
          _ => 'mois',
        };
        context.read<WalletProvider>().fetchSummary(filter: filter);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommandeProvider>().load();
      context.read<MissionProvider>().fetchMissions(true);
      context.read<WalletProvider>().fetchSummary(filter: 'jour');
    });
  }

  @override
  void dispose() {
    _walletTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommandeProvider>();
    final missionProvider = context.watch<MissionProvider>();
    final walletProvider = context.watch<WalletProvider>();
    final auth = context.watch<AuthProvider>();
    
    // On trie les missions de la plus récente à la plus ancienne (par id décroissant)
    final activeMissions = missionProvider.missions
        .where((m) => m.statut != 'TERMINEE' && m.statut != 'ANNULEE')
        .toList()
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      
    final recentMissions = _showAllMissions 
        ? activeMissions 
        : activeMissions.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: (provider.isLoading || missionProvider.isLoading || walletProvider.isLoading)
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () async {
                  await provider.load();
                  await missionProvider.fetchMissions(true);
                  await walletProvider.fetchSummary();
                },
                child: _buildSelectedView(provider, missionProvider, walletProvider, recentMissions, auth),
              ),
      ),
      floatingActionButton: _selectedIndex != 2
          ? Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: FloatingActionButton.extended(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.patronneNouvelleMission,
                ),
                backgroundColor: AppColors.primaryContainer,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                icon: const Icon(Icons.add, color: Colors.white, size: 20),
                label: const Text(
                  'NOUVELLE TOURNÉE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildSelectedView(
    CommandeProvider provider,
    MissionProvider missionProvider,
    WalletProvider walletProvider,
    List<dynamic> recentMissions,
    AuthProvider auth,
  ) {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardView(provider, missionProvider, walletProvider, recentMissions, auth);
      case 1:
        return _buildHistoryView(walletProvider, missionProvider);
      case 2:
        return _buildProfileView(auth, walletProvider);
      default:
        return _buildDashboardView(provider, missionProvider, walletProvider, recentMissions, auth);
    }
  }

  // --- VIEWS ---

  Widget _buildDashboardView(CommandeProvider provider, MissionProvider missionProvider, WalletProvider walletProvider, List<dynamic> recentMissions, AuthProvider auth) {
    // Si on est dans le dashboard, on veut idéalement voir les gains du jour.
    // WalletProvider a un summary qui dépend du currentFilter.
    // Si le filtre n'est pas "jour", le badge affichera la somme du filtre actif. 
    // Pour simplifier, on affiche le total des gainsPlateforme + gainsEspeces du summary actuel.
    final totalRevenus = (walletProvider.summary?.gainsPlateforme ?? 0) + (walletProvider.summary?.gainsEspeces ?? 0);
    return CustomScrollView(
      slivers: [
        // Premium Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.containerMargin,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=100&q=80',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "${AppStrings.bonjour}, ${auth.user?.prenom ?? 'Client'} 👋",
                    style: AppTypography.textTheme.headlineSmall?.copyWith(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryContainer,
                    ),
                  ),
                ),
                _buildNotificationBell(),
              ],
            ),
          ),
        ),

        // Revenues Card (Full width blue card with vector shape and wallet icon)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.containerMargin,
            ),
            child: Container(
              height: 104,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryContainer.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -10,
                    top: -10,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: -15,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppStrings.revenusJour.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              CurrencyFormatter.format(totalRevenus.toInt()),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.gutter)),

        // Metric Row (Courses and Pending)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.containerMargin,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    icon: Icons.local_shipping_outlined,
                    iconColor: const Color(0xFF10B981),
                    iconBgColor: const Color(0xFFE6F7F0),
                    value: '${provider.coursesJour}',
                    title: 'Courses du jour',
                  ),
                ),
                const SizedBox(width: AppSpacing.gutter),
                Expanded(
                  child: _buildMetricCard(
                    icon: Icons.assignment_outlined,
                    iconColor: const Color(0xFFEF4444),
                    iconBgColor: const Color(0xFFFEE2E2),
                    value: '${provider.enAttente}',
                    title: 'En attente',
                  ),
                ),
              ],
            ),
          ),
        ),

        // Recent Missions Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.containerMargin,
              AppSpacing.lg,
              AppSpacing.containerMargin,
              AppSpacing.sm,
            ),
            child: Text(
              'Mes Tournées actives',
              style: AppTypography.textTheme.headlineSmall?.copyWith(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
        ),

        // Missions List
        if (recentMissions.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Aucune tournée pour le moment.')),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final mission = recentMissions[index];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.containerMargin,
                    0,
                    AppSpacing.containerMargin,
                    AppSpacing.gutter,
                  ),
                  child: Card(
                    margin: EdgeInsets.zero,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.patronneDetailTournee,
                          arguments: mission.id,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: mission.statut == 'ASSIGNEE' 
                                    ? Colors.green.withOpacity(0.1) 
                                    : Colors.orange.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.delivery_dining,
                                color: mission.statut == 'ASSIGNEE' ? Colors.green : Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          mission.titre ?? mission.description,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (mission.dateDepart != null && DateTime.tryParse(mission.dateDepart!) != null)
                                        Text(
                                          DateFormat('dd/MM HH:mm').format(DateTime.parse(mission.dateDepart!)),
                                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    mission.description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${mission.commandes?.length ?? 0} commande${(mission.commandes?.length ?? 0) > 1 ? 's' : ''}',
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: mission.statut == 'ASSIGNEE' ? Colors.green : Colors.orange,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          mission.statut ?? 'EN_ATTENTE',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: recentMissions.length,
            ),
          ),
        if (missionProvider.missions.length > 5)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerMargin, vertical: 8),
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _showAllMissions = !_showAllMissions;
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryContainer,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                child: Text(_showAllMissions ? 'Voir moins' : 'Voir plus'),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 88)),
      ],
    );
  }

  Widget _buildHistoryView(WalletProvider walletProvider, MissionProvider missionProvider) {
    final summary = walletProvider.summary;
    final completedMissions = missionProvider.missions
        .where((m) => m.statut == 'TERMINEE')
        .toList()
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.containerMargin,
              vertical: AppSpacing.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Portefeuille & Gains',
                  style: AppTypography.textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryContainer,
                  ),
                ),
                _buildNotificationBell(),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.containerMargin),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: TabBar(
                controller: _walletTabController,
                indicator: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey.shade600,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                dividerColor: Colors.transparent,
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

        if (summary != null)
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
                          label: 'Espèces à récupérer',
                          amount: summary.especesEnAttenteDeRemise.toInt(),
                          color: Colors.orange.shade600,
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
                'Historique des tournées terminées',
                style: TextStyle(
                  fontSize: 18,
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
                final totalGain = mission.commandes?.fold(0.0, (sum, cmd) => sum + cmd.montantTotal!) ?? 0.0;
                
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.containerMargin,
                    0,
                    AppSpacing.containerMargin,
                    AppSpacing.gutter,
                  ),
                  child: Card(
                    margin: EdgeInsets.zero,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        // Utiliser le résumé backend si disponible
                        MissionSummaryModel summaryModel;
                        if (mission.resumeFinancier != null) {
                          final r = mission.resumeFinancier!;
                          summaryModel = MissionSummaryModel(
                            totalColisLivres: r.colisLivres,
                            totalColisEchoues: r.colisEchoues,
                            totalEspecesCollectees: r.especesCollectees,
                            montantARemettreAuxMarchands: r.aRemettreAuMarchand,
                            gainsLivreur: r.gainsLivreur,
                            gainsPlateforme: r.gainsPlateforme,
                            mission: mission,
                          );
                        } else {
                          summaryModel = MissionSummaryModel(
                            totalColisLivres: 0,
                            totalColisEchoues: 0,
                            totalEspecesCollectees: 0,
                            montantARemettreAuxMarchands: 0,
                            gainsLivreur: 0,
                            mission: mission,
                          );
                        }

                        Navigator.pushNamed(
                          context,
                          AppRoutes.missionSummary,
                          arguments: summaryModel,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.task_alt,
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
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0E7FF),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text('TERMINÉ',
                                      style: TextStyle(
                                        color: Color(0xFF4F46E5),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      )),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Voir le résumé complet',
                                  style: TextStyle(fontSize: 13, color: AppColors.secondary, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Total: ${CurrencyFormatter.format(totalGain.toInt())}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: completedMissions.length,
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 88)),
      ],
    );
  }

  Widget _buildGainCard({
    required String label,
    required int amount,
    required Color color,
    bool isCurrency = true,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isCurrency ? CurrencyFormatter.format(amount) : amount.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileView(AuthProvider auth, WalletProvider walletProvider) {
    final user = auth.user;
    final totalRevenus = (walletProvider.summary?.gainsPlateforme ?? 0) + (walletProvider.summary?.gainsEspeces ?? 0);
    final livraisons = walletProvider.summary?.totalLivraisons ?? 0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Premium Header
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 30, left: 24, right: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryContainer,
                  AppColors.primaryContainer.withOpacity(0.8),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: const NetworkImage(
                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=250&q=80',
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.edit, color: AppColors.primaryContainer, size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${user?.prenom ?? ''} ${user?.nom ?? ''}'.trim().isEmpty
                      ? 'Profil'
                      : '${user?.prenom ?? ''} ${user?.nom ?? ''}'.trim(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user?.role ?? 'Patronne Boutique',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(AppSpacing.containerMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Statistiques
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Revenus du jour',
                        CurrencyFormatter.format(totalRevenus.toInt()),
                        Icons.account_balance_wallet_rounded,
                        AppColors.primaryContainer,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Colis livrés',
                        livraisons.toString(),
                        Icons.local_shipping_rounded,
                        Colors.blue.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Informations Personnelles
                const Text(
                  'Informations Personnelles',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      _buildProfileRow(Icons.phone_rounded, 'Téléphone', user?.telephone ?? 'Non renseigné', Colors.green),
                      const Divider(height: 24),
                      _buildProfileRow(Icons.storefront_rounded, 'Boutique', 'Boutique (Mock)', AppColors.primaryContainer),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Informations de Paiement
                const Text(
                  'Moyen de Paiement',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                  ),
                  child: user?.numeroMobileMoney != null && user!.numeroMobileMoney!.isNotEmpty
                      ? _buildProfileRow(
                          Icons.account_balance_rounded,
                          user.operateurMobileMoney ?? 'Mobile Money',
                          user.numeroMobileMoney!,
                          Colors.orange,
                        )
                      : Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
                              child: const Icon(Icons.warning_rounded, color: Colors.orange, size: 20),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Text(
                                'Aucun numéro Mobile Money configuré',
                                style: TextStyle(color: Colors.black54, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 48),

                // Déconnexion
                OutlinedButton.icon(
                  onPressed: () async {
                    await auth.logout();
                    if (mounted) {
                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade200, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text('SE DÉCONNECTER', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value, Color iconColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  // --- SUBWIDGETS & HELPERS ---

  Widget _buildNotificationBell() {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.notifications);
      },
      child: Stack(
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
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    required String title,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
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
    final color = selected ? AppColors.primaryContainer : Colors.grey.shade400;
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
              color: selected ? AppColors.primaryContainer : Colors.transparent,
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
