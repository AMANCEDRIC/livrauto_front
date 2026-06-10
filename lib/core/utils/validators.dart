abstract final class Validators {
  static String? required(String? value, {String message = 'Ce champ est requis'}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? phone(String? value) {
    final err = required(value);
    if (err != null) return err;
    final digits = value!.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) return 'Numéro de téléphone invalide';
    return null;
  }

  static String? email(String? value) {
    final err = required(value);
    if (err != null) return err;
    final pattern = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!pattern.hasMatch(value!.trim())) return 'E-mail invalide';
    return null;
  }

  static String? montant(String? value) {
    final err = required(value);
    if (err != null) return err;
    final parsed = int.tryParse(value!.replaceAll(RegExp(r'\s'), ''));
    if (parsed == null || parsed <= 0) return 'Montant invalide';
    return null;
  }

  static int? parseMontant(String value) {
    return int.tryParse(value.replaceAll(RegExp(r'\s'), ''));
  }
}
