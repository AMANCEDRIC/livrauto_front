import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/utils/validators.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/core/widgets/labeled_field.dart';
import 'package:livrauto/features/auth/data/auth_repository.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';
import 'package:provider/provider.dart';

enum LocalUserRole { patronne, livreur }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  LocalUserRole _role = LocalUserRole.patronne;

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      nom: _nomController.text.trim(),
      prenom: _prenomController.text.trim(),
      telephone: _phoneController.text.trim(),
      password: _passwordController.text,
      role: _role == LocalUserRole.patronne ? 'MERCHANT' : 'LIVREUR',
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? AppStrings.erreurGenerique)),
      );
      return;
    }
    final route = auth.role?.toUpperCase() == 'LIVREUR'
        ? AppRoutes.livreurMissions
        : AppRoutes.patronneDashboard;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.register)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.containerMargin),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: 'Nom complet',
                  child: TextFormField(
                    controller: _nomController,
                    validator: Validators.required,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: 'Prénom',
                  child: TextFormField(
                    controller: _prenomController,
                    validator: Validators.required,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: AppStrings.phone,
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: Validators.phone,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: AppStrings.password,
                  child: TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    validator: Validators.required,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Type de compte', style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                SegmentedButton<LocalUserRole>(
                  segments: const [
                    ButtonSegment(
                      value: LocalUserRole.patronne,
                      label: Text(AppStrings.rolePatronne),
                    ),
                    ButtonSegment(
                      value: LocalUserRole.livreur,
                      label: Text(AppStrings.roleLivreur),
                    ),
                  ],
                  selected: {_role},
                  onSelectionChanged: (s) => setState(() => _role = s.first),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: AppStrings.register,
                  isLoading: auth.isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
