import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_card.dart';
import '../../data/progress_store.dart';
import '../shell/root_shell.dart';

// Muestra la bienvenida hasta que se elige un idioma; después, la app.
class LanguageGate extends StatelessWidget {
  const LanguageGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageStore.instance,
      builder: (context, _) => LanguageStore.instance.hasChosen
          ? const RootShell()
          : const LanguageWelcomePage(),
    );
  }
}

class LanguageWelcomePage extends StatefulWidget {
  const LanguageWelcomePage({super.key});

  @override
  State<LanguageWelcomePage> createState() => _LanguageWelcomePageState();
}

class _LanguageWelcomePageState extends State<LanguageWelcomePage> {
  bool _busy = false;

  List<Color> _colors(AppLanguage language) {
    if (!language.available) {
      return const [Color(0xFF9E9E9E), Color(0xFFBDBDBD)];
    }
    switch (language.code) {
      case 'ko':
        return const [AppColors.mint, AppColors.violet];
      default:
        return const [AppColors.violet, AppColors.coral];
    }
  }

  Future<void> _choose(AppLanguage language) async {
    if (_busy) return;
    setState(() => _busy = true);
    // Primero el idioma; el progreso se lee con su clave.
    await LanguageStore.instance.select(language);
    await ProgressStore.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.violet, AppColors.coral],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.record_voice_over_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Speakeasy',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Aprende idiomas como se habla de verdad.',
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 36),
            const Text(
              '¿Qué idioma quieres aprender?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Podrás cambiarlo cuando quieras desde Inicio.',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            for (final language in AppLanguage.all)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _LanguageCard(
                  language: language,
                  colors: _colors(language),
                  onTap: language.available && !_busy
                      ? () => _choose(language)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.colors,
    required this.onTap,
  });

  final AppLanguage language;
  final List<Color> colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      colors: colors,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(18),
            ),
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  language.nativeName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  language.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  language.available ? language.blurb : 'Próximamente',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Icon(
            language.available ? Icons.chevron_right : Icons.lock_outline,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}