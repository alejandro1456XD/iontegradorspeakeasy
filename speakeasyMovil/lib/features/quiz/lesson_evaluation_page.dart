import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_card.dart';
import '../../data/content_repository.dart';
import '../../data/models/lesson_content.dart';
import '../../data/progress_store.dart';
import '../lessons/exercise_card.dart';
import '../lessons/lesson_catalog.dart';

// Verde si aprueba, violeta si pasa el mínimo y coral si está por debajo.
Color scoreColor(int percent) {
  if (percent >= ProgressStore.passAverage) return AppColors.mint;
  if (percent >= ProgressStore.passMinimum) return AppColors.violet;
  return AppColors.coral;
}

class LessonEvaluationPage extends StatefulWidget {
  const LessonEvaluationPage({super.key, required this.lesson});

  final Lesson lesson;

  @override
  State<LessonEvaluationPage> createState() => _LessonEvaluationPageState();
}

class _LessonEvaluationPageState extends State<LessonEvaluationPage> {
  late Future<List<Exercise>> _future;
  final Map<int, bool> _firstTry = <int, bool>{};
  int _index = 0;
  int _round = 0;
  bool _solved = false;
  Map<Skill, int>? _result;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  // Usa el banco propio de la evaluación o, si no hay, los ejercicios de la lección.
  Future<List<Exercise>> _load() async {
    const repo = ContentRepository();
    final own = await repo.loadEvaluationExercises(widget.lesson.file);
    final exercises =
        own ?? (await repo.loadLessonContent(widget.lesson.file)).exercises;

    final ordered = <Exercise>[];
    for (final skill in Skill.values) {
      ordered.addAll(exercises.where((e) => e.skill == skill));
    }
    return ordered;
  }

  void _restart() {
    setState(() {
      _future = _load();
      _firstTry.clear();
      _index = 0;
      _round++;
      _solved = false;
      _result = null;
    });
  }

  // Solo cuenta el primer intento de cada pregunta.
  void _onAttempt(bool correct) {
    _firstTry.putIfAbsent(_index, () => correct);
  }

  Map<Skill, int> _scores(List<Exercise> exercises) {
    final total = <Skill, int>{};
    final right = <Skill, int>{};
    for (final entry in exercises.asMap().entries) {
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

  void _next(List<Exercise> exercises) {
    if (_index < exercises.length - 1) {
      setState(() {
        _index++;
        _solved = false;
      });
      return;
    }

    final scores = _scores(exercises);
    ProgressStore.instance.recordLessonEvaluation(widget.lesson.id, {
      for (final entry in scores.entries) entry.key.name: entry.value,
    });
    setState(() => _result = scores);
  }

  String _advice(Skill skill) {
    switch (skill) {
      case Skill.read:
        return LanguageStore.instance.current.hasKanji
            ? 'repasa el vocabulario y los kanji de la lección.'
            : 'repasa el vocabulario de la lección.';
      case Skill.write:
        return 'practica escribiendo las frases con el teclado ${LanguageStore.instance.current.adjective}.';
      case Skill.listen:
        return 'vuelve a escuchar los diálogos y las frases de la lección.';
      case Skill.speak:
        return 'repite en voz alta las frases del diálogo.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evaluación')),
      body: FutureBuilder<List<Exercise>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final exercises = snapshot.data!;
          if (exercises.isEmpty) {
            return const Center(
              child: Text('Esta lección todavía no tiene preguntas.'),
            );
          }

          final result = _result;
          return result != null
              ? _buildResult(result)
              : _buildQuestion(exercises);
        },
      ),
    );
  }

  Widget _buildQuestion(List<Exercise> exercises) {
    final exercise = exercises[_index];
    final sameSkill = exercises.where((e) => e.skill == exercise.skill).length;
    final position = exercises
        .take(_index + 1)
        .where((e) => e.skill == exercise.skill)
        .length;
    final isLast = _index == exercises.length - 1;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '${exercise.skill.label} · $position de $sameSkill',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.violet,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Pregunta ${_index + 1} de ${exercises.length}',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: _index / exercises.length,
          minHeight: 8,
        ),
        const SizedBox(height: 20),
        ExerciseCard(
          key: ValueKey('$_round-$_index'),
          exercise: exercise,
          solved: _solved,
          evaluation: true,
          onAttempt: _onAttempt,
          onSolved: () => setState(() => _solved = true),
        ),
        if (_solved) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: () => _next(exercises),
              child: Text(isLast ? 'Ver resultado' : 'Siguiente'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResult(Map<Skill, int> scores) {
    final byName = {
      for (final entry in scores.entries) entry.key.name: entry.value,
    };
    final passed = ProgressStore.passesRule(byName);
    final average =
        (scores.values.fold<int>(0, (a, b) => a + b) / scores.length).round();
    final weakest = scores.entries.reduce((a, b) => a.value <= b.value ? a : b);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        GradientCard(
          colors: passed
              ? const [AppColors.mint, AppColors.violet]
              : const [AppColors.coral, AppColors.violet],
          child: Column(
            children: [
              Icon(
                passed ? Icons.emoji_events_outlined : Icons.refresh,
                size: 56,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              Text(
                passed ? '¡Aprobada!' : 'Aún no',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                'Promedio $average %',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final entry in scores.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SkillBar(skill: entry.key, percent: entry.value),
          ),
        const SizedBox(height: 8),
        Text(
          passed
              ? 'Cumples la regla: promedio de ${ProgressStore.passAverage} % y ninguna nota bajo ${ProgressStore.passMinimum} %.'
              : 'Para aprobar necesitas un promedio de ${ProgressStore.passAverage} % y ninguna nota bajo ${ProgressStore.passMinimum} %. Tu punto más débil es ${weakest.key.label}: ${_advice(weakest.key)}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.ink),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: _restart,
            child: const Text('Repetir evaluación'),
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

class _SkillBar extends StatelessWidget {
  const _SkillBar({required this.skill, required this.percent});

  final Skill skill;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(percent);

    return Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(
            skill.label,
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
