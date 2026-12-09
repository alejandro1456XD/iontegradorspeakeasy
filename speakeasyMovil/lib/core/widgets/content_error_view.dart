import 'package:flutter/material.dart';

// Mensaje amigable cuando falla la carga de un archivo de contenido
// (assets/content/...), en vez de mostrarle a la persona la excepción
// cruda de Dart. El detalle técnico solo se imprime en la consola de
// desarrollo, nunca en pantalla.
class ContentErrorView extends StatelessWidget {
  const ContentErrorView({
    super.key,
    this.message = 'No se pudo cargar este contenido. Intenta de nuevo más tarde.',
    this.error,
  });

  final String message;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    if (error != null) debugPrint('Fallo al cargar contenido: $error');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: Colors.black38,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
