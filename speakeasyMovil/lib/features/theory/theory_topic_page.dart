import 'package:flutter/material.dart';

import '../../core/widgets/content_error_view.dart';
import '../../data/content_repository.dart';
import '../../data/models/lesson_content.dart';
import '../../data/models/theory_topic.dart';
import '../lessons/theory_card.dart';

class TheoryTopicPage extends StatefulWidget {
  const TheoryTopicPage({super.key, required this.topic});

  final TheoryTopic topic;

  @override
  State<TheoryTopicPage> createState() => _TheoryTopicPageState();
}

class _TheoryTopicPageState extends State<TheoryTopicPage> {
  late final Future<List<TheoryBlock>> _future;

  @override
  void initState() {
    super.initState();
    _future = const ContentRepository().loadTheoryBlocks(
      widget.topic.file ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic.title)),
      body: FutureBuilder<List<TheoryBlock>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ContentErrorView(
              message: 'No se pudo cargar el tema.',
              error: snapshot.error,
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final block in snapshot.data!)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TheoryCard(block: block),
                ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }
}