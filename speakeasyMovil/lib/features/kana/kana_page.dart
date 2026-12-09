import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/content_error_view.dart';
import '../../data/content_repository.dart';
import '../../data/models/kana_character.dart';
import '../../data/progress_store.dart';
import '../writing/writing_practice_page.dart';
import 'kanji_tab.dart';

class KanaPage extends StatefulWidget {
  const KanaPage({super.key});

  @override
  State<KanaPage> createState() => _KanaPageState();
}

class _KanaPageState extends State<KanaPage> {
  late final Future<Map<String, KanaSet>> _sets;

  @override
  void initState() {
    super.initState();
    _sets = _loadSets();
  }

  // Carga cada archivo una sola vez, aunque lo usen varias unidades.
  Future<Map<String, KanaSet>> _loadSets() async {
    final repo = ContentRepository();
    final files = kanaUnits.map((unit) => unit.file).toSet();
    final entries = await Future.wait(
      files.map((file) async => MapEntry(file, await repo.loadKana(file))),
    );
    return Map.fromEntries(entries);
  }

  @override
  Widget build(BuildContext context) {
    final language = LanguageStore.instance.current;
    final scripts = language.scripts;

    return DefaultTabController(
      length: scripts.length + (language.hasKanji ? 1 : 0),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Abecedarios'),
          bottom: TabBar(
            tabs: [
              for (final script in scripts) Tab(text: script.label),
              if (language.hasKanji) const Tab(text: 'Kanji'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final script in scripts)
              _KanaLoader(script: script.filePrefix, sets: _sets),
            if (language.hasKanji) const KanjiTab(),
          ],
        ),
      ),
    );
  }
}

class _KanaLoader extends StatelessWidget {
  const _KanaLoader({required this.script, required this.sets});

  final String script;
  final Future<Map<String, KanaSet>> sets;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, KanaSet>>(
      future: sets,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ContentErrorView(
            message: 'No se pudo cargar el abecedario.',
            error: snapshot.error,
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return _KanaTab(script: script, sets: snapshot.data!);
      },
    );
  }
}

class _KanaTab extends StatelessWidget {
  const _KanaTab({required this.script, required this.sets});

  final String script;
  final Map<String, KanaSet> sets;

  @override
  Widget build(BuildContext context) {
    final units = kanaUnits
        .where((unit) => unit.file.startsWith(script))
        .toList();

    return ListenableBuilder(
      listenable: ProgressStore.instance,
      builder: (context, _) {
        final store = ProgressStore.instance;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final unit in units) ...[
              Builder(
                builder: (context) {
                  final unlocked = store.isUnlocked(unit.requires);
                  final chars = unlocked
                      ? sets[unit.file]!.characters
                            .where((c) => unit.groups.contains(c.group))
                            .toList()
                      : <KanaCharacter>[];
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          unit.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      if (unlocked && LanguageStore.instance.current.hasStrokes)
                        TextButton(
                          onPressed: () => _openWriting(
                            context,
                            unit.title,
                            chars,
                          ),
                          child: const Text('Escribir'),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              if (store.isUnlocked(unit.requires))
                _KanaGrid(
                  characters: sets[unit.file]!.characters
                      .where((c) => unit.groups.contains(c.group))
                      .toList(),
                )
              else
                _LockedNotice(requiredId: unit.requires!),
              const SizedBox(height: 28),
            ],
          ],
        );
      },
    );
  }
}

void _openWriting(
  BuildContext context,
  String title,
  List<KanaCharacter> chars,
) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => WritingPracticePage(
        title: title,
        targets: [for (final c in chars) WritingTarget(c.char, c.romaji)],
      ),
    ),
  );
}

class _KanaGrid extends StatelessWidget {
  const _KanaGrid({required this.characters});

  final List<KanaCharacter> characters;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: characters.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemBuilder: (context, index) =>
          _KanaTile(character: characters[index]),
    );
  }
}

class _LockedNotice extends StatelessWidget {
  const _LockedNotice({required this.requiredId});

  final String requiredId;

  @override
  Widget build(BuildContext context) {
    final previous = kanaUnits.firstWhere((u) => u.id == requiredId).title;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6E2EE),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: Colors.black54),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Completa "$previous" con al menos ${ProgressStore.passThreshold} % para desbloquear.',
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _KanaTile extends StatelessWidget {
  const _KanaTile({required this.character});

  final KanaCharacter character;

  void _showDetail(BuildContext context) {
    final navigator = Navigator.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                character.char,
                style: const TextStyle(
                  fontSize: 80,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              Text(
                character.romaji,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.violet,
                ),
              ),
              const Divider(height: 32),
              Text(
                '${character.word}  ·  ${character.wordReading}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                character.meaning,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              if (LanguageStore.instance.current.hasStrokes) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => WritingPracticePage(
                          title: character.char,
                          targets: [
                            WritingTarget(character.char, character.romaji),
                          ],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.draw_outlined),
                  label: const Text('Practicar trazos'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showDetail(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              child: Text(
                character.char,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              character.romaji,
              style: const TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ],
        ),
      ),
    );
  }
}
