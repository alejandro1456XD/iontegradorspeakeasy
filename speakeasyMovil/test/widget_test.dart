import 'package:flutter_test/flutter_test.dart';

import 'package:speakeasy/main.dart';

void main() {
  testWidgets('La app abre en la pantalla de bienvenida para elegir idioma',
      (tester) async {
    await tester.pumpWidget(const SpeakeasyApp());
    await tester.pump();

    expect(find.text('Speakeasy'), findsOneWidget);
    expect(find.text('¿Qué idioma quieres aprender?'), findsOneWidget);
  });
}
