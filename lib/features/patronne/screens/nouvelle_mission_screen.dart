import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/features/missions/providers/mission_provider.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart'; // Pour obtenir la liste des livreurs si besoin plus tard
import 'package:provider/provider.dart';

class NouvelleMissionScreen extends StatefulWidget {
  const NouvelleMissionScreen({super.key});

  @override
  State<NouvelleMissionScreen> createState() => _NouvelleMissionScreenState();
}

class _NouvelleMissionScreenState extends State<NouvelleMissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  final _descriptionController = TextEditingController();
  // Pour l'instant, on n'a pas d'API qui liste spécifiquement les livreurs, 
  // on va donc permettre de créer la mission sans livreur assigné.
  // TODO: Ajouter la sélection du livreur quand l'endpoint GET /api/users?role=LIVREUR sera dispo.

  @override
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<MissionProvider>();
    
    final ok = await provider.createMission(
      _descriptionController.text.trim(),
      titre: _titreController.text.trim(),
    );
    
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tournée créée avec succès !')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Erreur lors de la création de la tournée')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MissionProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Nouvelle Tournée',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.containerMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionHeader('DÉTAILS DE LA TOURNÉE'),
                    const SizedBox(height: 12),
                    _buildLabel('Titre de la tournée'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _titreController,
                      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                      decoration: const InputDecoration(
                        hintText: 'Ex: Tournée Abidjan Nord',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Description'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descriptionController,
                      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                      decoration: const InputDecoration(
                        hintText: 'Ex: Tournée Cocody Matin',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primaryContainer.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.primaryContainer, size: 20),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Après avoir créé cette tournée, vous pourrez y ajouter des commandes (points de livraison).',
                              style: TextStyle(fontSize: 13, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.containerMargin),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: SafeArea(
                child: AppButton(
                  label: 'CRÉER LA TOURNÉE',
                  isLoading: provider.isLoading,
                  onPressed: _submit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.grey.shade600,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }
}
