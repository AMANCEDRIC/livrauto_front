import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/utils/currency_formatter.dart';
import 'package:livrauto/core/utils/validators.dart';
import 'package:livrauto/features/commandes/providers/commande_provider.dart';
import 'package:livrauto/features/missions/providers/mission_provider.dart';
import 'package:livrauto/core/models/mission_model.dart';
import 'package:provider/provider.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';

class NouvelleCommandeScreen extends StatefulWidget {
  const NouvelleCommandeScreen({super.key});

  @override
  State<NouvelleCommandeScreen> createState() => _NouvelleCommandeScreenState();
}

class _NouvelleCommandeScreenState extends State<NouvelleCommandeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _phoneController = TextEditingController();
  final _adresseController = TextEditingController();
  final _colisController = TextEditingController();
  final _livraisonController = TextEditingController(text: '1500');

  int? _missionId;
  
  bool _argsRead = false;
  Timer? _debounce;
  bool _isFetchingClient = false;
  String? _clientFoundMessage;
  String _completePhoneNumber = '';

  void _onPhoneChanged(PhoneNumber phone) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    _completePhoneNumber = phone.completeNumber;
    final val = _completePhoneNumber;
    
    // Clear message if length is short
    if (phone.number.trim().length < 8) {
      if (_clientFoundMessage != null) {
        setState(() => _clientFoundMessage = null);
      }
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 800), () async {
      setState(() => _isFetchingClient = true);
      
      final provider = context.read<CommandeProvider>();
      final client = await provider.fetchClientByTelephone(val.trim());
      
      if (!mounted) return;
      
      if (client != null) {
        setState(() {
          _nomController.text = client['nom'] ?? '';
          _clientFoundMessage = 'Client existant trouvé';
        });
      } else {
        setState(() {
          _clientFoundMessage = null;
        });
      }
      
      setState(() => _isFetchingClient = false);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MissionProvider>().fetchMissions(true); // isMerchant = true
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsRead) {
      _argsRead = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      debugPrint('[NouvelleCommande] arguments received: $args (type: ${args?.runtimeType})');
      if (args is int) {
        _missionId = args;
      } else if (args is num) {
        _missionId = args.toInt();
      }
      debugPrint('[NouvelleCommande] _missionId set to: $_missionId');
    }
  }

  int get _colis => Validators.parseMontant(_colisController.text) ?? 0;
  int get _livraison => Validators.parseMontant(_livraisonController.text) ?? 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _nomController.dispose();
    _phoneController.dispose();
    _adresseController.dispose();
    _colisController.dispose();
    _livraisonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    debugPrint('[NouvelleCommande] _submit called, _missionId=$_missionId');
    if (!_formKey.currentState!.validate()) {
      debugPrint('[NouvelleCommande] Form validation failed');
      return;
    }
    final provider = context.read<CommandeProvider>();
    if (_missionId == null) {
      debugPrint('[NouvelleCommande] ERROR: missionId is null!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une mission')),
      );
      return;
    }
    
    final ok = await provider.createCommande({
      'missionId': _missionId,
      'adresseLivraison': _adresseController.text.trim(),
      'clientNom': _nomController.text.trim(),
      'clientTelephone': _phoneController.text.trim(),
      'notesLivraison': 'À livrer',
      'fraisLivraison': _livraison.toDouble(),
      'colis': [
        {
          'description': 'Colis',
          'quantite': 1,
          'valeurUnitaire': _colis.toDouble(),
        }
      ],
    });
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Commande créée avec succès !')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Erreur lors de la création')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommandeProvider>();

    final totalVal = CurrencyFormatter.montantClient(
      montantColis: _colis,
      fraisLivraison: _livraison,
    );
    final votrePartVal = _colis > 0 ? CurrencyFormatter.partPatronne(_colis) : 0;
    final partLivreurVal = _livraison > 0 ? CurrencyFormatter.partLivreur(_livraison) : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          AppStrings.nouvelleCommande,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.containerMargin),
            child: CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=100&q=80',
              ),
            ),
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.containerMargin),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CLIENT SECTION
                    _buildSectionHeader('INFORMATIONS CLIENT'),
                    const SizedBox(height: 12),
                    _buildLabel('Nom du client'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nomController,
                      validator: Validators.required,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Ex: Awa Koné',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildLabel('Numéro WhatsApp du client'),
                    const SizedBox(height: 6),
                    IntlPhoneField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      initialCountryCode: 'CI',
                      disableLengthCheck: true,
                      invalidNumberMessage: 'Numéro de téléphone invalide',
                      onChanged: _onPhoneChanged,
                      decoration: InputDecoration(
                        hintText: 'Ex: 07 12 34 56 78',
                        suffixIcon: _isFetchingClient 
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                              )
                            : null,
                      ),
                    ),
                    if (_clientFoundMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _clientFoundMessage!,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    _buildLabel('Adresse de livraison'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _adresseController,
                      validator: Validators.required,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Ex: Yopougon, Pharmacie Bel Air',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // FINANCIAL SECTION
                    _buildSectionHeader('DÉTAILS FINANCIERS'),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Montant colis'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _colisController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                validator: Validators.montant,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  suffixText: 'F CFA',
                                  suffixStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Frais livraison'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _livraisonController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                validator: Validators.montant,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  suffixText: 'F CFA',
                                  suffixStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Custom styled breakdown card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total client',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                '${CurrencyFormatter.format(totalVal)} CFA',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryContainer,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: Colors.black12),
                          const SizedBox(height: 12),
                          _buildBreakdownRow(
                            'Votre part (colis - 100 F)',
                            '${CurrencyFormatter.format(votrePartVal)} CFA',
                          ),
                          const SizedBox(height: 8),
                          _buildBreakdownRow(
                            'Part livreur (livraison complète)',
                            '${CurrencyFormatter.format(partLivreurVal)} CFA',
                          ),
                          const SizedBox(height: 8),
                          _buildBreakdownRow(
                            'Commission plateforme',
                            '100 F CFA',
                            isSubtle: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Info text
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'La commission de 100 F est répartie équitablement entre vous et le livreur.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ASSIGN SECTION (Read-only)
                    _buildSectionHeader('ASSIGNATION'),
                    const SizedBox(height: 12),
                    _buildLabel('Mission associée'),
                    const SizedBox(height: 6),
                    (() {
                      final missionProv = context.watch<MissionProvider>();
                      final mission = missionProv.missions.firstWhere(
                        (m) => m.id == _missionId,
                        orElse: () => MissionModel(id: _missionId, titre: 'Tournée', description: ''),
                      );
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          mission.titre ?? mission.description,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    })(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
          // Pinned bottom button
          Container(
            padding: const EdgeInsets.all(AppSpacing.containerMargin),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
            ),
            child: SafeArea(
              child: ElevatedButton(
                onPressed: provider.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryContainer,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: provider.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.link, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Créer et envoyer le lien de paiement',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.grey.shade500,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildBreakdownRow(String label, String value, {bool isSubtle = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isSubtle ? Colors.grey.shade600 : Colors.black54,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSubtle ? FontWeight.normal : FontWeight.w600,
            color: isSubtle ? Colors.grey.shade600 : Colors.black87,
          ),
        ),
      ],
    );
  }
}
