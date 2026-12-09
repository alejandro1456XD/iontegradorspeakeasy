import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/lesson_content.dart';
import '../../data/progress_store.dart';
import '../lessons/lesson_catalog.dart';
import 'lesson_evaluation_page.dart';
import 'quiz_page.dart';

class EvaluatePage extends StatelessWidget {
  const EvaluatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Evaluar'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Lecciones'),
              Tab(text: 'Abecedarios'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _LessonEvalList(),
            QuizPage(),
          ],
        ),
      ),
    );
  }
}

class _LessonEvalList extends StatelessWidget {
  const _LessonEvalList();

  @override
  Widget build(BuildContext context) {
    final lessons = lessonCatalog
        .where((lesson) => lesson.kind == LessonKind.structured)
        .toList();

    return ListenableBuilder(
      listenable: ProgressStore.instance,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Cada evaluación tiene cuatro notas: leer, escribir, escuchar y hablar.',
              style: TextStyle(fontSize: 16, color: AppColors.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'Para aprobar: promedio de ${ProgressStore.passAverage} % y ninguna nota bajo ${ProgressStore.passMinimum} %.',
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            for (final lesson in lessons)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _LessonEvalTile(lesson: lesson),
              ),
          ],
        );
      },
    );
  }
}

class _LessonEvalTile extends StatelessWidget {
  const _LessonEvalTile({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final store = ProgressStore.instance;
    final unlocked = store.isUnlocked(lesson.requiresUnit);
    final scores = store.evalFor(lesson.id);
    final passed = store.isLessonEvalPassed(lesson.id);

    return Opacity(
      opacity: unlocked ? 1 : 0.55,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: unlocked
              ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LessonEvaluationPage(lesson: lesson),
                    ),
                  )
              : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lesson.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (!unlocked)
                      const Icon(Icons.lock_outline, color: Colors.black54)
                    else if (passed)
                      const Icon(Icons.verified, color: AppColors.mint)
                    else
                      const Icon(Icons.chevron_right, color: AppColors.violet),
                  ],
                ),
                const SizedBox(height: 8),
                if (!unlocked)
                  const Text(
                    'Completa la unidad anterior para desbloquear',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  )
                else if (scores == null)
                  const Text(
                    'Aún no evaluada',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final skill in Skill.values)
                        if (scores.containsKey(skill.name))
                          _ScoreChip(
                            label: skill.label,
                            percent: scores[skill.name]!,
                          ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(percent);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label $percent %',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}