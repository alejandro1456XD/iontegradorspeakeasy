import 'package:flutter/material.dart';

import 'core/language/app_language.dart';
import 'core/theme/app_theme.dart';
import 'data/progress_store.dart';
import 'features/home/language_welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Primero el idioma: el progreso se lee con la clave de ese idioma.
  await LanguageStore.instance.load();
  await ProgressStore.instance.load();
  runApp(const SpeakeasyApp());
}

class SpeakeasyApp extends StatelessWidget {
  const SpeakeasyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Speakeasy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const LanguageGate(),
    );
  }
}