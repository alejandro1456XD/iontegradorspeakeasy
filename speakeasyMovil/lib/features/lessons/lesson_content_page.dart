import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/content_error_view.dart';
import '../../core/widgets/speak_button.dart';
import '../../data/content_repository.dart';
import '../../data/models/lesson_content.dart';
import '../../data/models/theory_topic.dart';
import '../../data/progress_store.dart';
import '../theory/theory_topic_page.dart';
import 'exercise_card.dart';
import 'kanji_card.dart';
import 'lesson_catalog.dart';
import 'lesson_helpers.dart';

class LessonContentPage extends StatefulWidget {
  const LessonContentPage({super.key, required this.lesson});

  final Lesson lesson;

  @override
  State<LessonContentPage> createState() => _LessonContentPageState();
}

class _LessonContentPageState extends State<LessonContentPage> {
  late final Future<LessonContent> _future;
  final Set<int> _solved = <int>{};

  @override
  void initState() {
    super.initState();
    _future = const ContentRepository().loadLessonContent(widget.lesson.file);
  }

  void _markSolved(int index) {
    setState(() => _solved.add(index));
  }

  void _finish() {
    ProgressStore.instance.completeLesson(widget.lesson.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: FutureBuilder<LessonContent>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ContentErrorView(
              message: 'No se pudo cargar esta lección.',
              error: snapshot.error,
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final content = snapshot.data!;
          final total = content.exercises.length;
          final allSolved = _solved.length == total;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _TheoryLinks(ids: widget.lesson.theoryIds),
              const _SectionTitle('Vocabulario'),
              for (final item in content.vocab)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _VocabCard(item: item),
                ),
              const SizedBox(height: 12),
              if (content.kanji.isNotEmpty) ...[
                const _SectionTitle('Kanji nuevos'),
                for (final item in content.kanji)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: KanjiCard(item: item),
                  ),
                const SizedBox(height: 12),
              ],
              if (content.grammar.isNotEmpty) ...[
                const _SectionTitle('Gramática'),
                for (final point in content.grammar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _GrammarCard(point: point),
                  ),
                const SizedBox(height: 12),
              ],
              const _SectionTitle('Diálogo'),
              for (final line in content.dialogue) ...[
                if (line.scene != null) _SceneLabel(text: line.scene!),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DialogueBubble(line: line),
                ),
              ],
              const SizedBox(height: 12),
              const _SectionTitle('Ejercicios'),
              _SkillSummary(exercises: content.exercises),
              const SizedBox(height: 14),
              for (final entry in content.exercises.asMap().entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ExerciseCard(
                    exercise: entry.value,
                    solved: _solved.contains(entry.key),
                    onSolved: () => _markSolved(entry.key),
                  ),
                ),
              if (allSolved) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _finish,
                    child: const Text('Terminar lección'),
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

// Enlaces a los temas de la pestaña Teoría que corresponden a esta lección.
class _TheoryLinks extends StatelessWidget {
  const _TheoryLinks({required this.ids});

  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    if (ids.isEmpty) return const SizedBox.shrink();

    return FutureBuilder<List<TheoryTopic>>(
      future: const ContentRepository().loadTheoryIndex(),
      builder: (context, snapshot) {
        final topics = (snapshot.data ?? const <TheoryTopic>[])
            .where((t) => ids.contains(t.id) && !t.soon)
            .toList();
        if (topics.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle('Teoría de esta lección'),
            for (final topic in topics)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AppColors.violet.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TheoryTopicPage(topic: topic),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.violet,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  topic.title,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Repasa cuándo se usa y cuándo no',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppColors.violet,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}

class _SkillSummary extends StatelessWidget {
  const _SkillSummary({required this.exercises});

  final List<Exercise> exercises;

  @override
  Widget build(BuildContext context) {
    final counts = <Skill, int>{};
    for (final exercise in exercises) {
      counts[exercise.skill] = (counts[exercise.skill] ?? 0) + 1;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final skill in Skill.values)
          if (counts.containsKey(skill))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.violet.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${skill.label} ${counts[skill]}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.violet,
                ),
              ),
            ),
      ],
    );
  }
}

class _GrammarCard extends StatelessWidget {
  const _GrammarCard({required this.point});

  final GrammarPoint point;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.violet.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            point.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.violet,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            point.explanation,
            style: const TextStyle(color: AppColors.ink),
          ),
          for (final ex in point.examples) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    ex.ja,
                    style: const TextStyle(fontSize: 19, color: AppColors.ink),
                  ),
                ),
                SpeakButton(text: ex.ja),
              ],
            ),
            Text(
              ex.romaji,
              style: const TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppColors.violet,
              ),
            ),
            Text(
              ex.es,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

class _SceneLabel extends StatelessWidget {
  const _SceneLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.violet.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.violet,
          ),
        ),
      ),
    );
  }
}

class _VocabCard extends StatelessWidget {
  const _VocabCard({required this.item});

  final VocabItem item;

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Text(
                item.ja,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.romaji,
                  style: const TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: AppColors.violet,
                  ),
                ),
              ),
              SpeakButton(text: speakable(item.ja)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.es,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.usage,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble({required this.line});

  final DialogueLine line;

  @override
  Widget build(BuildContext context) {
    final isA = line.speaker == 'A';

    return Row(
      mainAxisAlignment: isA ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 4, 14),
            decoration: BoxDecoration(
              color: isA
                  ? Colors.white
                  : AppColors.violet.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        line.ja,
                        style: const TextStyle(
                          fontSize: 20,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        line.romaji,
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: AppColors.violet,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        line.es,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                SpeakButton(text: line.ja),
              ],
            ),
          ),
        ),
      ],
    );
  }
}