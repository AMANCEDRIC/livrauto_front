import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_routes.dart';
import 'package:livrauto/core/constants/app_spacing.dart';
import 'package:livrauto/core/widgets/app_button.dart';
import 'package:livrauto/core/widgets/labeled_field.dart';
import 'package:livrauto/services/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _phoneController = TextEditingController();
  String _completePhoneNumber = '';
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phoneToSubmit = _completePhoneNumber.isNotEmpty 
      ? _completePhoneNumber 
      : _phoneController.text.trim();

    if (phoneToSubmit.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer votre numéro de téléphone')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ApiService().post(
        '/api/auth/forgot-password',
        data: {'telephone': phoneToSubmit},
      );
      
      if (!mounted) return;
      
      final otp = response.data['data']?.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Code envoyé (Test: $otp)')),
      );
      
      Navigator.pushNamed(
        context,
        AppRoutes.resetPassword,
        arguments: phoneToSubmit,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primary),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_reset, size: 80, color: AppColors.primaryContainer),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Mot de passe oublié ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Entrez votre numéro de téléphone pour recevoir un code de réinitialisation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 32),
                LabeledField(
                  label: 'Téléphone',
                  child: IntlPhoneField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    initialCountryCode: 'CI',
                    disableLengthCheck: true,
                    decoration: InputDecoration(
                      hintText: 'Ex: 0102030405',
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.secondary, width: 2)),
                    ),
                    onChanged: (phone) => _completePhoneNumber = phone.completeNumber,
                  ),
                ),
                const SizedBox(height: 32),
                AppButton(
                  label: 'Envoyer le code',
                  isLoading: _isLoading,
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
