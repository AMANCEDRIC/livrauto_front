import 'package:livrauto/features/paiement/models/commande_model.dart';
import 'package:livrauto/features/paiement/models/livreur_model.dart';
import 'package:livrauto/services/api_service.dart';

class CommandeRepository {
  CommandeRepository({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  /// Données de démo jusqu'à connexion backend.
  static final List<CommandeModel> _demo = [
    CommandeModel(
      id: 'cmd_1',
      clientNom: 'Kouamé',
      clientTelephone: '0707080910',
      adresse: 'Yopougon, Pharmacie Bel Air',
      montantColis: 7000,
      fraisLivraison: 1500,
      status: CommandeStatus.livre,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
        14,
        30,
      ),
    ),
    CommandeModel(
      id: 'cmd_2',
      clientNom: 'Bamba',
      clientTelephone: '0712345678',
      adresse: 'Cocody',
      montantColis: 10500,
      fraisLivraison: 1500,
      status: CommandeStatus.enCours,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
        15,
        45,
      ),
    ),
    CommandeModel(
      id: 'cmd_3',
      clientNom: 'Koné',
      clientTelephone: '0700000002',
      adresse: 'Abobo',
      montantColis: 4500,
      fraisLivraison: 1000,
      status: CommandeStatus.enAttentePaiement,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    // 5 additional delivered commands today to total 32,500 F of daily revenue
    CommandeModel(
      id: 'cmd_demo_4',
      clientNom: 'Awa',
      clientTelephone: '0700000003',
      adresse: 'Plateau',
      montantColis: 5050,
      fraisLivraison: 1000,
      status: CommandeStatus.livre,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    CommandeModel(
      id: 'cmd_demo_5',
      clientNom: 'Amadou',
      clientTelephone: '0700000004',
      adresse: 'Adjamé',
      montantColis: 6050,
      fraisLivraison: 1000,
      status: CommandeStatus.livre,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    CommandeModel(
      id: 'cmd_demo_6',
      clientNom: 'Clarisse',
      clientTelephone: '0700000005',
      adresse: 'Treichville',
      montantColis: 4050,
      fraisLivraison: 1000,
      status: CommandeStatus.livre,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    CommandeModel(
      id: 'cmd_demo_7',
      clientNom: 'Mamadou',
      clientTelephone: '0700000006',
      adresse: 'Koumassi',
      montantColis: 8050,
      fraisLivraison: 1000,
      status: CommandeStatus.livre,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    CommandeModel(
      id: 'cmd_demo_8',
      clientNom: 'Fatou',
      clientTelephone: '0700000007',
      adresse: 'Port-Bouët',
      montantColis: 2600,
      fraisLivraison: 1000,
      status: CommandeStatus.livre,
      livreurId: 'liv_1',
      livreurNom: 'Kouassi Yao',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  Future<List<CommandeModel>> fetchCommandes() async {
    try {
      final response = await _api.get<List<dynamic>>('/commandes');
      return (response.data ?? [])
          .map((e) => CommandeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List.from(_demo);
    }
  }

  Future<CommandeModel> createCommande({
    required String clientNom,
    required String clientTelephone,
    required String adresse,
    required int montantColis,
    required int fraisLivraison,
    String? livreurId,
  }) async {
    final body = {
      'client_nom': clientNom,
      'client_telephone': clientTelephone,
      'adresse': adresse,
      'montant_colis': montantColis,
      'frais_livraison': fraisLivraison,
      'livreur_id': livreurId,
    };
    try {
      final response = await _api.post<Map<String, dynamic>>('/commandes', data: body);
      return CommandeModel.fromJson(response.data!);
    } catch (_) {
      final cmd = CommandeModel(
        id: 'cmd_${DateTime.now().millisecondsSinceEpoch}',
        clientNom: clientNom,
        clientTelephone: clientTelephone,
        adresse: adresse,
        montantColis: montantColis,
        fraisLivraison: fraisLivraison,
        status: CommandeStatus.enCours,
        livreurId: livreurId,
        livreurNom: livreurId != null ? 'Kouassi Yao' : null,
        createdAt: DateTime.now(),
      );
      _demo.insert(0, cmd);
      return cmd;
    }
  }

  Future<List<LivreurModel>> fetchLivreurs() async {
    try {
      final response = await _api.get<List<dynamic>>('/livreurs');
      return (response.data ?? [])
          .map((e) => LivreurModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [
        LivreurModel(id: 'liv_1', nom: 'Kouassi Yao', telephone: '0700000001'),
      ];
    }
  }

  bool _isToday(DateTime? date) {
    if (date == null) return false;
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  int revenusDuJour(List<CommandeModel> commandes) {
    return commandes
        .where((c) => c.status == CommandeStatus.livre && _isToday(c.createdAt))
        .fold(0, (sum, c) => sum + c.montantColis - 50);
  }

  int coursesDuJour(List<CommandeModel> commandes) {
    return commandes.where((c) => _isToday(c.createdAt)).length;
  }

  int enAttenteCount(List<CommandeModel> commandes) {
    return commandes
        .where(
          (c) =>
              c.status == CommandeStatus.enAttentePaiement ||
              c.status == CommandeStatus.enCours,
        )
        .length;
  }
}
