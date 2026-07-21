import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/widgets/app_button.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({Key? key}) : super(key: key);

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numeroController = TextEditingController();
  
  String? _selectedOperateur;
  bool _useRegistrationNumber = false;

  final List<Map<String, String>> _operateurs = [
    {'value': 'WAVE', 'label': 'Wave'},
    {'value': 'MTN_MONEY', 'label': 'MTN Mobile Money'},
    {'value': 'ORANGE_MONEY', 'label': 'Orange Money'},
    {'value': 'MOOV_MONEY', 'label': 'Moov Money'},
  ];

  @override
  void dispose() {
    _numeroController.dispose();
    super.dispose();
  }

  void _onCheckboxChanged(bool? value) {
    setState(() {
      _useRegistrationNumber = value ?? false;
      if (_useRegistrationNumber) {
        final authProvider = context.read<AuthProvider>();
        _numeroController.text = authProvider.user?.telephone ?? '';
      } else {
        _numeroController.clear();
      }
    });
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<AuthProvider>();
      
      final success = await provider.updateMobileMoney(
        numeroMobileMoney: _numeroController.text.trim(),
        operateurMobileMoney: _selectedOperateur!,
      );

      if (!mounted) return;

      if (success) {
        // Rediriger vers l'écran d'accueil
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Erreur lors de la mise à jour'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complétez votre profil'),
        automaticallyImplyLeading: false, // Empêche de revenir en arrière
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  size: 80,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Configuration Mobile Money',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Afin de recevoir vos paiements (payouts) automatiquement, vous devez configurer votre compte Mobile Money de réception.',
                  style: TextStyle(fontSize: 16, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                // Opérateur Mobile Money
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Opérateur Mobile Money',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.business),
                  ),
                  value: _selectedOperateur,
                  items: _operateurs.map((op) {
                    return DropdownMenuItem(
                      value: op['value'],
                      child: Text(op['label']!),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedOperateur = val;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Veuillez choisir un opérateur' : null,
                ),
                const SizedBox(height: 16),
                
                // Numéro Mobile Money
                TextFormField(
                  controller: _numeroController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Numéro Mobile Money',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.phone_android),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer votre numéro';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                
                // Checkbox "Utiliser mon numéro d'inscription"
                CheckboxListTile(
                  title: const Text("Utiliser mon numéro d'inscription"),
                  value: _useRegistrationNumber,
                  onChanged: _onCheckboxChanged,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                
                const SizedBox(height: 32),
                
                AppButton(
                  label: 'Enregistrer mon compte',
                  onPressed: _submit,
                  isLoading: isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
