import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_strings.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, this.message = AppStrings.chargement});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black26,
      alignment: Alignment.center,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(message),
            ],
          ),
        ),
      ),
    );
  }

  static void show(BuildContext context, {String? message}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LoadingOverlay(message: message ?? AppStrings.chargement),
    );
  }

  static void hide(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }
}
