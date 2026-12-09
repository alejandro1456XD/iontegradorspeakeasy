import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/content_repository.dart';
import '../../data/models/kanji_group.dart';
import '../../data/models/lesson_content.dart';
import '../lessons/kanji_card.dart';
import '../writing/writing_practice_page.dart';
import 'kanji_practice.dart';

// Un archivo por lote; se agregan aquí al crecer el contenido.
const List<String> _files = [
  'kanji_n5_01.json',
  'kanji_n5_02.json',
  'kanji_n5_03.json',
];

class KanjiTab extends StatefulWidget {
  const KanjiTab({super.key});

  @override
  State<KanjiTab> createState() => _KanjiTabState();
}

class _KanjiTabState extends State<KanjiTab> {
  late final Future<List<KanjiGroup>> _groups;

  @override
  void initState() {
    super.initState();
    _groups = _load();
  }

  Future<List<KanjiGroup>> _load() async {
    const repo = ContentRepository();
    final lists = await Future.wait(_files.map(repo.loadKanjiGroups));
    return [for (final list in lists) ...list];
  }

  void _practice(
    BuildContext context,
    String title,
    List<KanjiItem> items,
    List<KanjiItem> pool,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            KanjiPracticePage(title: title, items: items, pool: pool),
      ),
    );
  }

  void _write(BuildContext context, String title, List<KanjiItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WritingPracticePage(
          title: title,
          targets: [for (final k in items) WritingTarget(k.char, k.meaning)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<KanjiGroup>>(
      future: _groups,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final groups = snapshot.data!;
        final all = [for (final g in groups) ...g.kanji];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${all.length} kanji de N5 disponibles. Toca el altavoz para oír la palabra de ejemplo.',
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _practice(context, 'todos los kanji', all, all),
              icon: const Icon(Icons.fitness_center),
              label: const Text('Practicar todos'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _write(context, 'todos los kanji', all),
              icon: const Icon(Icons.draw_outlined),
              label: const Text('Escribir todos'),
            ),
            const SizedBox(height: 20),
            for (final group in groups) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${group.title} (${group.kanji.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        _practice(context, group.title, group.kanji, all),
                    child: const Text('Practicar'),
                  ),
                  TextButton(
                    onPressed: () => _write(context, group.title, group.kanji),
                    child: const Text('Escribir'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final item in group.kanji)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: KanjiCard(item: item),
                ),
              const SizedBox(height: 18),
            ],
          ],
        );
      },
    );
  }
}