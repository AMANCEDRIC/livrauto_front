import 'package:livrauto/features/paiement/models/commande_model.dart';
import 'package:livrauto/services/api_service.dart';

class MissionRepository {
  MissionRepository({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  static final List<CommandeModel> _demo = [
    // --- TODAY (active missions) ---
    CommandeModel(
      id: 'liv_m1',
      clientNom: 'Kouamé',
      clientTelephone: '0707080910',
      adresse: 'Yopougon, Pharmacie Bel Air',
      montantColis: 7000,
      fraisLivraison: 1500,
      status: CommandeStatus.enAttentePaiement,
      livreurId: 'liv_1',
      createdAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 14, 30),
    ),
    CommandeModel(
      id: 'liv_m2',
      clientNom: 'Bamba',
      clientTelephone: '0712345678',
      adresse: 'Cocody',
      montantColis: 10500,
      fraisLivraison: 1550,
      status: CommandeStatus.enCours,
      livreurId: 'liv_1',
      createdAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 15, 45),
    ),
    // --- 24 Oct equivalent (yesterday / day -1): 3 courses → 3×1550-50=4500 F gains ---
    _demoLivree('liv_h1', 'Ahou', '0700000011', 'Abobo', 5000, 1550, -1, 9, 0),
    _demoLivree('liv_h2', 'Traoré', '0700000012', 'Marcory', 4500, 1550, -1, 11, 30),
    _demoLivree('liv_h3', 'Cissé', '0700000013', 'Plateau', 6000, 1550, -1, 14, 0),
    // --- 23 Oct equivalent (day -2): 1 course → 1450 F gain ---
    _demoLivree('liv_h4', 'Diabaté', '0700000014', 'Treichville', 3000, 1500, -2, 10, 0),
    // --- 22 Oct equivalent (day -3): 3 courses → 3×1450=4350 F gains ---
    _demoLivree('liv_h5', 'Ouédraogo', '0700000015', 'Koumassi', 7000, 1500, -3, 8, 0),
    _demoLivree('liv_h6', 'Coulibaly', '0700000016', 'Port-Bouët', 5500, 1500, -3, 12, 0),
    _demoLivree('liv_h7', 'Sangaré', '0700000017', 'Adjamé', 8000, 1500, -3, 16, 0),
    // --- Day -4: 2 courses → 2900 F ---
    _demoLivree('liv_h8', 'N\'Guessan', '0700000018', 'Cocody', 4000, 1500, -4, 9, 0),
    _demoLivree('liv_h9', 'Konaté', '0700000019', 'Yopougon', 3500, 1500, -4, 14, 0),
    // --- Day -5: 3 courses → 4350 F ---
    _demoLivree('liv_h10', 'Bakayoko', '0700000020', 'Plateau', 5000, 1500, -5, 9, 0),
    _demoLivree('liv_h11', 'Touré', '0700000021', 'Abobo', 4000, 1500, -5, 11, 0),
    _demoLivree('liv_h12', 'Bah', '0700000022', 'Treichville', 6000, 1500, -5, 15, 0),
    // --- Day -6: 2 courses → 2900 F ---
    _demoLivree('liv_h13', 'Sawadogo', '0700000023', 'Cocody', 4500, 1500, -6, 10, 0),
    _demoLivree('liv_h14', 'Koné', '0700000024', 'Marcory', 5000, 1500, -6, 14, 0),
    // --- Earlier this month (for 87 500 F monthly total) ---
    _demoLivree('liv_m1a', 'Aya', '0700000025', 'Plateau', 5000, 1500, -8, 9, 0),
    _demoLivree('liv_m2a', 'Adou', '0700000026', 'Abobo', 4000, 1500, -9, 10, 0),
    _demoLivree('liv_m3a', 'Fofana', '0700000027', 'Cocody', 6000, 1500, -10, 9, 0),
    _demoLivree('liv_m4a', 'Kourouma', '0700000028', 'Yopougon', 5500, 1500, -10, 13, 0),
    _demoLivree('liv_m5a', 'Soro', '0700000029', 'Treichville', 4000, 1500, -11, 9, 0),
    _demoLivree('liv_m6a', 'Guei', '0700000030', 'Adjamé', 5000, 1500, -12, 10, 0),
    _demoLivree('liv_m7a', 'Bamba', '0700000031', 'Koumassi', 6000, 1500, -13, 9, 0),
    _demoLivree('liv_m8a', 'Diomande', '0700000032', 'Plateau', 4500, 1500, -14, 11, 0),
    _demoLivree('liv_m9a', 'Keita', '0700000033', 'Cocody', 5500, 1500, -15, 9, 0),
    _demoLivree('liv_m10a', 'Camara', '0700000034', 'Abobo', 4000, 1500, -16, 10, 0),
    _demoLivree('liv_m11a', 'Sylla', '0700000035', 'Yopougon', 5000, 1500, -17, 9, 0),
    _demoLivree('liv_m12a', 'Barry', '0700000036', 'Treichville', 6000, 1500, -18, 10, 0),
    _demoLivree('liv_m13a', 'Diallo', '0700000037', 'Adjamé', 4500, 1500, -19, 9, 0),
    _demoLivree('liv_m14a', 'Dembélé', '0700000038', 'Marcory', 5000, 1500, -20, 10, 0),
  ];

  static CommandeModel _demoLivree(
    String id,
    String nom,
    String tel,
    String quartier,
    int colis,
    int livraison,
    int daysAgo,
    int hour,
    int minute,
  ) {
    final now = DateTime.now();
    return CommandeModel(
      id: id,
      clientNom: nom,
      clientTelephone: tel,
      adresse: quartier,
      montantColis: colis,
      fraisLivraison: livraison,
      status: CommandeStatus.livre,
      livreurId: 'liv_1',
      createdAt: DateTime(now.year, now.month, now.day + daysAgo, hour, minute),
    );
  }

  Future<List<CommandeModel>> fetchMissions() async {
    try {
      final response = await _api.get<List<dynamic>>('/missions');
      return (response.data ?? [])
          .map((e) => CommandeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List.from(_demo);
    }
  }

  Future<void> confirmerLivraison(String commandeId) async {
    try {
      await _api.post('/missions/$commandeId/confirmer');
    } catch (_) {
      final index = _demo.indexWhere((m) => m.id == commandeId);
      if (index >= 0) {
        _demo[index] = _demo[index].copyWith(
          status: CommandeStatus.enAttentePaiement,
        );
      }
    }
  }

  int _gainMission(CommandeModel m) => m.fraisLivraison - 50;

  bool _isToday(DateTime? d) {
    if (d == null) return false;
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  int gainsDuJour(List<CommandeModel> missions) {
    return missions
        .where((m) => m.status == CommandeStatus.livre && _isToday(m.createdAt))
        .fold(0, (s, m) => s + _gainMission(m));
  }

  int gainsMois(List<CommandeModel> missions) {
    final now = DateTime.now();
    return missions
        .where(
          (m) =>
              m.status == CommandeStatus.livre &&
              m.createdAt != null &&
              m.createdAt!.year == now.year &&
              m.createdAt!.month == now.month,
        )
        .fold(0, (sum, m) => sum + _gainMission(m));
  }

  /// Gains par jour sur les 7 derniers jours (index 0 = il y a 6 jours).
  List<int> gainsParJourSemaine(List<CommandeModel> missions) {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day - (6 - i));
      return missions
          .where(
            (m) =>
                m.status == CommandeStatus.livre &&
                m.createdAt != null &&
                m.createdAt!.year == day.year &&
                m.createdAt!.month == day.month &&
                m.createdAt!.day == day.day,
          )
          .fold(0, (s, m) => s + _gainMission(m));
    });
  }
}
