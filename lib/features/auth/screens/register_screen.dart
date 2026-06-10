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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _role = UserRole.patronne;

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      nom: _nomController.text.trim(),
      email: _emailController.text.trim(),
      telephone: _phoneController.text.trim(),
      password: _passwordController.text,
      role: _role,
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? AppStrings.erreurGenerique)),
      );
      return;
    }
    final route = auth.role == UserRole.livreur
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
                  label: AppStrings.email,
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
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
                SegmentedButton<UserRole>(
                  segments: const [
                    ButtonSegment(
                      value: UserRole.patronne,
                      label: Text(AppStrings.rolePatronne),
                    ),
                    ButtonSegment(
                      value: UserRole.livreur,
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
