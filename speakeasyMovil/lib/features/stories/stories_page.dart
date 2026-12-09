import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/content_error_view.dart';
import '../../core/widgets/gradient_card.dart';
import '../../core/widgets/speak_button.dart';
import '../../data/content_repository.dart';
import '../../data/models/story.dart';
import '../../data/progress_store.dart';

class StoryList extends StatelessWidget {
  const StoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Story>>(
      future: const ContentRepository().loadStories(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ContentErrorView(
            message: 'No se pudieron cargar los cuentos.',
            error: snapshot.error,
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final stories = snapshot.data!;
        return ListenableBuilder(
          listenable: ProgressStore.instance,
          builder: (context, _) {
            return Column(
              children: [
                for (final story in stories)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _StoryCard(story: story),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    final store = ProgressStore.instance;
    final unlocked = store.isUnlocked(story.requiresUnit);
    final done = store.isLessonDone(story.id);

    final String subtitle;
    if (done) {
      subtitle = 'Completado';
    } else if (unlocked) {
      subtitle = '${story.questions.length} preguntas al final';
    } else {
      subtitle = 'Completa la unidad de kana para desbloquear';
    }

    return GradientCard(
      colors: unlocked
          ? const [AppColors.mint, AppColors.violet]
          : const [Color(0xFF9E9E9E), Color(0xFFBDBDBD)],
      onTap: unlocked
          ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StoryReaderPage(story: story),
                ),
              )
          : null,
      child: Row(
        children: [
          const Icon(Icons.auto_stories, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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

class StoryReaderPage extends StatefulWidget {
  const StoryReaderPage({super.key, required this.story});

  final Story story;

  @override
  State<StoryReaderPage> createState() => _StoryReaderPageState();
}

class _StoryReaderPageState extends State<StoryReaderPage> {
  final Set<int> _revealed = <int>{};
  final Set<int> _wrong = <int>{};
  int _current = 0;
  bool _done = false;

  void _toggle(int index) {
    setState(() {
      if (!_revealed.add(index)) _revealed.remove(index);
    });
  }

  void _answer(int index) {
    final question = widget.story.questions[_current];
    if (index != question.answer) {
      setState(() => _wrong.add(index));
      return;
    }

    final isLast = _current == widget.story.questions.length - 1;
    if (isLast) {
      setState(() => _done = true);
      ProgressStore.instance.completeLesson(widget.story.id);
    } else {
      setState(() {
        _current++;
        _wrong.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final total = story.questions.length;
    final question = story.questions[_current];

    return Scaffold(
      appBar: AppBar(title: Text(story.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Toca una línea para ver romaji y traducción.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 14),
          for (final entry in story.lines.asMap().entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _LineCard(
                line: entry.value,
                revealed: _revealed.contains(entry.key),
                onTap: () => _toggle(entry.key),
              ),
            ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: _done
                ? const Text(
                    '¡Cuento completado!',
                    style: TextStyle(
                      color: AppColors.mint,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pregunta ${_current + 1} de $total',
                        style: const TextStyle(
                          color: AppColors.violet,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        question.text,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final entry in question.options.asMap().entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: OutlinedButton(
                            onPressed: _wrong.contains(entry.key)
                                ? null
                                : () => _answer(entry.key),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              alignment: Alignment.centerLeft,
                              foregroundColor: AppColors.ink,
                              disabledForegroundColor: AppColors.coral,
                            ),
                            child: Text(entry.value),
                          ),
                        ),
                      if (_wrong.isNotEmpty)
                        const Text(
                          'Casi. Intenta otra opción.',
                          style: TextStyle(
                            color: AppColors.coral,
                            fontWeight: FontWeight.w600,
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

class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.line,
    required this.revealed,
    required this.onTap,
  });

  final StoryLine line;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      line.ja,
                      style: const TextStyle(fontSize: 22, color: AppColors.ink),
                    ),
                    if (revealed) ...[
                      const SizedBox(height: 4),
                      Text(
                        line.romaji,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          color: AppColors.violet,
                        ),
                      ),
                      Text(
                        line.es,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ],
                ),
              ),
              SpeakButton(text: line.ja),
            ],
          ),
        ),
      ),
    );
  }
}