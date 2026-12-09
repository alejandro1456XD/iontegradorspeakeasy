import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_card.dart';
import '../../data/progress_store.dart';
import 'language_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: ProgressStore.instance,
        builder: (context, _) {
          final store = ProgressStore.instance;
          final language = LanguageStore.instance.current;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      '¡Hola!',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  LanguageButton(),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                language.tagline,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _StatTile(label: 'Lecciones', value: '${store.completedLessons}'),
                  const SizedBox(width: 12),
                  _StatTile(label: 'Evaluaciones', value: '${store.quizzesTaken}'),
                  const SizedBox(width: 12),
                  _StatTile(label: 'Mejor', value: '${store.bestPercent} %'),
                ],
              ),
              const SizedBox(height: 24),
              _QuickCard(
                colors: const [AppColors.violet, AppColors.coral],
                icon: Icons.translate,
                title: 'Abecedarios',
                subtitle: language.alphabetSubtitle,
                onTap: () => onNavigate(1),
              ),
              const SizedBox(height: 14),
              _QuickCard(
                colors: const [AppColors.violet, AppColors.mint],
                icon: Icons.lightbulb_outline,
                title: 'Teoría',
                subtitle: 'Cuándo usar cada partícula y cada forma',
                onTap: () => onNavigate(2),
              ),
              const SizedBox(height: 14),
              _QuickCard(
                colors: const [AppColors.mint, AppColors.violet],
                icon: Icons.menu_book_outlined,
                title: 'Lecciones',
                subtitle: 'Diálogos, vocabulario y cuentos',
                onTap: () => onNavigate(3),
              ),
              const SizedBox(height: 14),
              _QuickCard(
                colors: const [AppColors.coral, AppColors.mint],
                icon: Icons.quiz_outlined,
                title: 'Evaluar',
                subtitle: 'Pon a prueba lo que ya sabes',
                onTap: () => onNavigate(4),
              ),
              const SizedBox(height: 14),
              _QuickCard(
                colors: const [AppColors.mint, AppColors.coral],
                icon: Icons.style_outlined,
                title: 'Repasar',
                subtitle:
                    'Repaso espaciado: las tarjetas vuelven justo antes de que las olvides',
                onTap: () => onNavigate(5),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.colors,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final List<Color> colors;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      colors: colors,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white),
        ],
      ),
    );
  }
}