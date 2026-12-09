import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/lesson_content.dart';
import '../lessons/exercise_card.dart';
import '../quiz/lesson_evaluation_page.dart' show scoreColor;

List<String> _pick(
  Iterable<String> candidates,
  String exclude,
  int count,
  Random rnd,
) {
  final list = candidates.toSet().toList()
    ..remove(exclude)
    ..shuffle(rnd);
  return list.take(count).toList();
}

Map<String, dynamic> _choice({
  required String type,
  required String question,
  required String correct,
  required List<String> wrongs,
  String? audio,
}) {
  final options = [correct, ...wrongs]..shuffle(Random());
  return {
    'type': type,
    'question': question,
    'options': options,
    'answer': options.indexOf(correct),
    if (audio != null) 'audio': audio,
  };
}

// Arma una sesión de práctica: leer, escuchar y escribir.
List<Exercise> buildKanjiExercises(
  List<KanjiItem> items,
  List<KanjiItem> pool, {
  int perSkill = 4,
}) {
  final rnd = Random();
  final maps = <Map<String, dynamic>>[];

  List<KanjiItem> pickItems() => ([...items]..shuffle(rnd)).take(perSkill).toList();

  // Leer: se alternan significado y lectura.
  final readItems = pickItems();
  for (var i = 0; i < readItems.length; i++) {
    final item = readItems[i];
    if (i.isEven) {
      maps.add(_choice(
        type: 'choice',
        question: '¿Qué significa ${item.char}?',
        correct: item.meaning,
        wrongs: _pick(pool.map((k) => k.meaning), item.meaning, 2, rnd),
      ));
    } else {
      maps.add(_choice(
        type: 'choice',
        question: '¿Cómo se lee ${item.word}?',
        correct: item.wordReading,
        wrongs: _pick(
          pool.map((k) => k.wordReading),
          item.wordReading,
          2,
          rnd,
        ),
      ));
    }
  }

  // Escuchar: suena la lectura y se elige la palabra escrita.
  for (final item in pickItems()) {
    maps.add(_choice(
      type: 'listen',
      question: '¿Qué palabra escuchas?',
      audio: item.wordReading,
      correct: item.word,
      wrongs: _pick(
        pool.where((k) => k.wordReading != item.wordReading).map((k) => k.word),
        item.word,
        2,
        rnd,
      ),
    ));
  }

  // Escribir: acepta hiragana o la palabra con kanji.
  for (final item in pickItems()) {
    maps.add({
      'type': 'write',
      'prompt': 'Escribe la palabra: ${item.word}',
      'hint': item.wordMeaning,
      'accept': [item.wordReading, item.word],
    });
  }

  return maps.map(Exercise.fromJson).toList();
}

class KanjiPracticePage extends StatefulWidget {
  const KanjiPracticePage({
    super.key,
    required this.title,
    required this.items,
    required this.pool,
  });

  final String title;
  final List<KanjiItem> items;
  final List<KanjiItem> pool;

  @override
  State<KanjiPracticePage> createState() => _KanjiPracticePageState();
}

class _KanjiPracticePageState extends State<KanjiPracticePage> {
  late List<Exercise> _exercises;
  final Map<int, bool> _firstTry = <int, bool>{};
  int _index = 0;
  int _round = 0;
  bool _solved = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _exercises = buildKanjiExercises(widget.items, widget.pool);
  }

  void _restart() {
    setState(() {
      _exercises = buildKanjiExercises(widget.items, widget.pool);
      _firstTry.clear();
      _index = 0;
      _round++;
      _solved = false;
      _done = false;
    });
  }

  // Solo cuenta el primer intento de cada pregunta.
  void _onAttempt(bool correct) {
    _firstTry.putIfAbsent(_index, () => correct);
  }

  void _next() {
    if (_index < _exercises.length - 1) {
      setState(() {
        _index++;
        _solved = false;
      });
    } else {
      setState(() => _done = true);
    }
  }

  Map<Skill, int> _scores() {
    final total = <Skill, int>{};
    final right = <Skill, int>{};
    for (final entry in _exercises.asMap().entries) {
      final skill = entry.value.skill;
      total[skill] = (total[skill] ?? 0) + 1;
      if (_firstTry[entry.key] == true) {
        right[skill] = (right[skill] ?? 0) + 1;
      }
    }
    return {
      for (final skill in Skill.values)
        if (total.containsKey(skill))
          skill: ((right[skill] ?? 0) * 100 / total[skill]!).round(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Práctica: ${widget.title}')),
      body: _done ? _buildResult() : _buildQuestion(),
    );
  }

  Widget _buildQuestion() {
    final exercise = _exercises[_index];
    final isLast = _index == _exercises.length - 1;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Pregunta ${_index + 1} de ${_exercises.length}',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: _index / _exercises.length,
          minHeight: 8,
        ),
        const SizedBox(height: 20),
        ExerciseCard(
          key: ValueKey('$_round-$_index'),
          exercise: exercise,
          solved: _solved,
          onAttempt: _onAttempt,
          onSolved: () => setState(() => _solved = true),
        ),
        if (_solved) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _next,
              child: Text(isLast ? 'Ver resultado' : 'Siguiente'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResult() {
    final scores = _scores();
    final average =
        (scores.values.fold<int>(0, (a, b) => a + b) / scores.length).round();
    final weakest = scores.entries.reduce((a, b) => a.value <= b.value ? a : b);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Text(
            '$average %',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: AppColors.violet,
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final entry in scores.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _Bar(label: entry.key.label, percent: entry.value),
          ),
        const SizedBox(height: 8),
        Text(
          average >= 80
              ? '¡Muy bien! Estos kanji ya se te están quedando.'
              : 'Tu punto más débil es ${weakest.key.label}. Repite la práctica: las preguntas cambian cada vez.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.ink),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: _restart,
            child: const Text('Practicar otra vez'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 56,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Volver'),
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(percent);

    return Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 12,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 48,
          child: Text(
            '$percent %',
            textAlign: TextAlign.right,
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
        ),
      ],
    );
  }
}