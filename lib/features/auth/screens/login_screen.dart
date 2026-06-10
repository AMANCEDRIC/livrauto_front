import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/constants/app_strings.dart';
import 'package:livrauto/core/theme/app_typography.dart';
import 'package:livrauto/core/utils/validators.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/core/widgets/labeled_field.dart';
import 'package:livrauto/features/auth/data/auth_repository.dart';
import 'package:livrauto/features/auth/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppStrings.appName,
                  style: AppTypography.textTheme.displayLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.login,
                  textAlign: TextAlign.center,
                  style: AppTypography.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.xl),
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
                  label: AppStrings.password,
                  child: TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    validator: Validators.required,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Démo : marie@boutique.ci → patronne · livreur@test.com → livreur',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 13,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: AppStrings.login,
                  isLoading: auth.isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
                  child: const Text('Pas de compte ? ${AppStrings.register}'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
