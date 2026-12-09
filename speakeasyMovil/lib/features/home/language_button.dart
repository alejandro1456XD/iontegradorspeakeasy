import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../data/progress_store.dart';

// Botón con el idioma activo; abre la lista para cambiarlo.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final language = LanguageStore.instance.current;

    return Material(
      color: Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: AppColors.violet.withValues(alpha: 0.25)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => _openSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language, size: 18, color: AppColors.violet),
              const SizedBox(width: 8),
              Text(
                language.nativeName,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const Icon(Icons.expand_more, size: 20, color: Colors.black54),
            ],
          ),
        ),
      ),
    );
  }

  void _openSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.sand,
      builder: (sheetContext) {
        final current = LanguageStore.instance.current;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Idioma que estudias',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Cada idioma guarda su propio progreso.',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 14),
                for (final language in AppLanguage.all)
                  _LanguageRow(
                    language: language,
                    selected: language.code == current.code,
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      // Primero el idioma; el progreso se lee con su clave.
                      await LanguageStore.instance.select(language);
                      await ProgressStore.instance.load();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = language.available;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.violet : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(
                    language.nativeName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: enabled ? AppColors.ink : Colors.black38,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        language.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: enabled ? AppColors.ink : Colors.black38,
                        ),
                      ),
                      if (!enabled)
                        const Text(
                          'Próximamente',
                          style: TextStyle(fontSize: 12, color: Colors.black38),
                        ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: AppColors.violet),
              ],
            ),
          ),
        ),
      ),
    );
  }
}