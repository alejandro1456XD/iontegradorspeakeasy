import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/speak_button.dart';
import '../../data/models/lesson_content.dart';
import 'exercise_card.dart';

class TheoryCard extends StatefulWidget {
  const TheoryCard({super.key, required this.block});

  final TheoryBlock block;

  @override
  State<TheoryCard> createState() => _TheoryCardState();
}

class _TheoryCardState extends State<TheoryCard> {
  final Set<int> _solved = <int>{};

  @override
  Widget build(BuildContext context) {
    final block = widget.block;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            block.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.violet,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            block.purpose,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: AppColors.ink,
            ),
          ),
          if (block.pattern != null) ...[
            const SizedBox(height: 12),
            _PatternBox(text: block.pattern!),
          ],
          if (block.uses.isNotEmpty)
            _Section(
              title: 'Cuándo sí',
              child: _Bullets(
                items: block.uses,
                icon: Icons.check_circle_outline,
                color: AppColors.mint,
              ),
            ),
          if (block.avoid.isNotEmpty)
            _Section(
              title: 'Cuándo no',
              child: _Bullets(
                items: block.avoid,
                icon: Icons.highlight_off,
                color: AppColors.coral,
              ),
            ),
          if (block.examples.isNotEmpty)
            _Section(
              title: 'Ejemplos',
              child: Column(
                children: [
                  for (final example in block.examples)
                    _ExampleTile(example: example),
                ],
              ),
            ),
          if (block.mistakes.isNotEmpty)
            _Section(
              title: 'Errores típicos',
              child: _Bullets(
                items: block.mistakes,
                icon: Icons.warning_amber_rounded,
                color: AppColors.coral,
              ),
            ),
          if (block.compareEs != null)
            _Section(
              title: 'Comparado con el español',
              child: Text(
                block.compareEs!,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: AppColors.ink,
                ),
              ),
            ),
          if (block.tip != null) ...[
            const SizedBox(height: 14),
            _TipBox(text: block.tip!),
          ],
          if (block.check.isNotEmpty)
            _Section(
              title: 'Comprueba lo que entendiste',
              child: Column(
                children: [
                  for (final entry in block.check.asMap().entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ExerciseCard(
                        exercise: entry.value,
                        solved: _solved.contains(entry.key),
                        onSolved: () =>
                            setState(() => _solved.add(entry.key)),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({
    required this.items,
    required this.icon,
    required this.color,
  });

  final List<String> items;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.35,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PatternBox extends StatelessWidget {
  const _PatternBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.violet.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.violet,
        ),
      ),
    );
  }
}

class _TipBox extends StatelessWidget {
  const _TipBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mint.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, size: 20, color: AppColors.ink),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({required this.example});

  final TheoryExample example;

  @override
  Widget build(BuildContext context) {
    if (!example.correct) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.coral.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.close, size: 20, color: AppColors.coral),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    example.ja,
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.ink,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  if (example.note != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      example.note!,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.check, size: 20, color: AppColors.mint),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  example.ja,
                  style: const TextStyle(fontSize: 19, color: AppColors.ink),
                ),
                Text(
                  example.romaji,
                  style: const TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppColors.violet,
                  ),
                ),
                Text(
                  example.es,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
            ),
          ),
          SpeakButton(text: example.ja),
        ],
      ),
    );
  }
}