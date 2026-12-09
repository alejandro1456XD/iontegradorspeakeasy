import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../data/content_repository.dart';
import '../../data/models/expression.dart';
import '../../data/progress_store.dart';
import 'lesson_catalog.dart';

class LessonPage extends StatefulWidget {
  const LessonPage({super.key, required this.lesson});

  final Lesson lesson;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  late final Future<List<Expression>> _future;
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _future = const ContentRepository().loadExpressions(
      LanguageStore.instance.current.code,
      widget.lesson.file,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next(int total) {
    if (_index < total - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      ProgressStore.instance.completeLesson(widget.lesson.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: FutureBuilder<List<Expression>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          final isLast = _index == items.length - 1;

          return Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    for (final e in items) _ExpressionCard(expression: e),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _next(items.length),
                    child: Text(isLast ? 'Terminar' : 'Siguiente'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExpressionCard extends StatelessWidget {
  const _ExpressionCard({required this.expression});

  final Expression expression;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          expression.phrase,
          style: const TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${expression.romaji}  ·  ${expression.register}',
          style: const TextStyle(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: AppColors.violet,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          expression.meaning,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Significado literal: ${expression.literal}',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 20),
        _InfoBlock(title: 'Cuándo usarla', text: expression.useWhen),
        const SizedBox(height: 12),
        Container(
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
                expression.example.ja,
                style: const TextStyle(fontSize: 20, color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              Text(
                expression.example.es,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _InfoBlock(
          title: 'Evítala con',
          text: expression.avoidWith.join(', '),
        ),
      ],
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.title, required this.text});

  final String title;
  final String text;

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
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.violet,
            ),
          ),
          const SizedBox(height: 6),
          Text(text, style: const TextStyle(color: AppColors.ink)),
        ],
      ),
    );
  }
}
