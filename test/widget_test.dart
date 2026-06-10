import 'package:flutter_test/flutter_test.dart';
import 'package:livrauto/app.dart';

void main() {
  testWidgets('Affiche l\'écran de connexion au démarrage', (WidgetTester tester) async {
    await tester.pumpWidget(const LivrautoApp());
    await tester.pumpAndSettle();

    expect(find.text("LIVR'AUTO"), findsOneWidget);
    expect(find.text('Connexion'), findsWidgets);
  });
}
