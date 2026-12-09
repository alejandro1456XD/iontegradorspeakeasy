import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_card.dart';
import '../../data/progress_store.dart';
import '../stories/stories_page.dart';
import 'lesson_catalog.dart';
import 'lesson_content_page.dart';
import 'lesson_page.dart';

class LessonsPage extends StatelessWidget {
  const LessonsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: ProgressStore.instance,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Lecciones',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 16),
              for (final lesson in lessonCatalog)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _LessonCard(lesson: lesson),
                ),
              if (LanguageStore.instance.current.hasStories) ...[
                const SizedBox(height: 16),
                const Text(
                  'Cuentos',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                const StoryList(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.lesson});

  final Lesson lesson;

  void _open(BuildContext context) {
    final page = lesson.kind == LessonKind.structured
        ? LessonContentPage(lesson: lesson)
        : LessonPage(lesson: lesson);

    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final store = ProgressStore.instance;
    final unlocked = store.isUnlocked(lesson.requiresUnit);
    final done = store.isLessonDone(lesson.id);

    return GradientCard(
      colors: unlocked
          ? lesson.colors
          : const [Color(0xFF9E9E9E), Color(0xFFBDBDBD)],
      onTap: unlocked ? () => _open(context) : null,
      child: Row(
        children: [
          Icon(lesson.icon, color: Colors.white, size: 34),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked ? lesson.subtitle : 'Completa la unidad anterior para desbloquear',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(
            !unlocked
                ? Icons.lock_outline
                : (done ? Icons.check_circle : Icons.chevron_right),
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
