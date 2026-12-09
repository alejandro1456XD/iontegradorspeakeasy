import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:speakeasy/core/widgets/content_error_view.dart';

void main() {
  testWidgets('muestra el mensaje amigable, no la excepción cruda',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ContentErrorView(
          message: 'No se pudo cargar esta lección.',
          error: FormatException('unexpected end of input'),
        ),
      ),
    );

    expect(find.text('No se pudo cargar esta lección.'), findsOneWidget);
    expect(find.textContaining('FormatException'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('usa el mensaje por defecto si no se da uno propio',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ContentErrorView()),
    );

    expect(
      find.text('No se pudo cargar este contenido. Intenta de nuevo más tarde.'),
      findsOneWidget,
    );
  });
}
