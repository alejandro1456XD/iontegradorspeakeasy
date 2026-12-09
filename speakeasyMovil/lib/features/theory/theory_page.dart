import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/content_error_view.dart';
import '../../data/content_repository.dart';
import '../../data/models/theory_topic.dart';
import 'theory_topic_page.dart';

class TheoryPage extends StatefulWidget {
  const TheoryPage({super.key});

  @override
  State<TheoryPage> createState() => _TheoryPageState();
}

class _TheoryPageState extends State<TheoryPage> {
  late final Future<List<TheoryTopic>> _future;

  @override
  void initState() {
    super.initState();
    _future = const ContentRepository().loadTheoryIndex();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<TheoryTopic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ContentErrorView(
              message: 'No se pudo cargar la teoría.',
              error: snapshot.error,
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final groups = <String, List<TheoryTopic>>{};
          for (final topic in snapshot.data!) {
            groups.putIfAbsent(topic.category, () => []).add(topic);
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Teoría',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Cuándo usar cada cosa, cómo se forma y qué errores evitar.',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 20),
              for (final entry in groups.entries) ...[
                Text(
                  entry.key,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                for (final topic in entry.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TopicCard(topic: topic),
                  ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.topic});

  final TheoryTopic topic;

  @override
  Widget build(BuildContext context) {
    final soon = topic.soon;

    return Opacity(
      opacity: soon ? 0.55 : 1,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: soon
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TheoryTopicPage(topic: topic),
                    ),
                  ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.violet.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    soon ? Icons.schedule : Icons.lightbulb_outline,
                    color: AppColors.violet,
                  ),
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
                      Text(
                        topic.subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                if (soon)
                  const Text(
                    'Próximamente',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  )
                else
                  const Icon(Icons.chevron_right, color: AppColors.violet),
              ],
            ),
          ),
        ),
      ),
    );
  }
}