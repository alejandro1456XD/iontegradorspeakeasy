import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_card.dart';
import '../../data/content_repository.dart';
import '../../data/models/kana_character.dart';
import '../../data/progress_store.dart';

class _Question {
  const _Question({required this.item, required this.options});

  final KanaCharacter item;
  final List<String> options;
}

class QuizPage extends StatelessWidget {
  const QuizPage({super.key});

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
                'Evaluación',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Necesitas ${ProgressStore.passThreshold} % para desbloquear la siguiente etapa.',
                style: const TextStyle(fontSize: 16, color: AppColors.ink),
              ),
              const SizedBox(height: 20),
              for (final unit in kanaUnits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _UnitTile(unit: unit),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _UnitTile extends StatelessWidget {
  const _UnitTile({required this.unit});

  final KanaUnit unit;

  @override
  Widget build(BuildContext context) {
    final store = ProgressStore.instance;
    final unlocked = store.isUnlocked(unit.requires);
    final passed = store.isPassed(unit.id);
    final best = store.bestFor(unit.id);

    final String subtitle;
    if (!unlocked) {
      final previous =
          kanaUnits.firstWhere((u) => u.id == unit.requires).title;
      subtitle = 'Completa "$previous" para desbloquear';
    } else if (best == 0) {
      subtitle = 'Aún no evaluado';
    } else {
      subtitle = 'Mejor resultado: $best %';
    }

    return GradientCard(
      colors: unlocked
          ? const [AppColors.violet, AppColors.coral]
          : const [Color(0xFF9E9E9E), Color(0xFFBDBDBD)],
      onTap: unlocked
          ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _QuizSession(unit: unit),
                ),
              )
          : null,
      child: Row(
        children: [
          Icon(
            !unlocked
                ? Icons.lock_outline
                : (passed ? Icons.verified : Icons.quiz_outlined),
            color: Colors.white,
            size: 34,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unit.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          if (unlocked)
            const Icon(Icons.chevron_right, color: Colors.white),
        ],
      ),
    );
  }
}

class _QuizSession extends StatefulWidget {
  const _QuizSession({required this.unit});

  final KanaUnit unit;

  @override
  State<_QuizSession> createState() => _QuizSessionState();
}

class _QuizSessionState extends State<_QuizSession> {
  static const int _maxQuestions = 10;

  final Random _random = Random();
  final List<KanaCharacter> _missed = <KanaCharacter>[];
  late Future<List<_Question>> _future;
  int _index = 0;
  int _score = 0;
  String? _selected;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _future = _buildQuestions();
  }

  Future<List<_Question>> _buildQuestions() async {
    final kanaSet = await const ContentRepository().loadKana(widget.unit.file);
    final pool = kanaSet.characters
        .where((c) => widget.unit.groups.contains(c.group))
        .toList()
      ..shuffle(_random);
    final allRomaji = pool.map((c) => c.romaji).toSet().toList();

    return pool.take(_maxQuestions).map((item) {
      final wrong = allRomaji.where((r) => r != item.romaji).toList()
        ..shuffle(_random);
      final options = [item.romaji, ...wrong.take(3)]..shuffle(_random);
      return _Question(item: item, options: options);
    }).toList();
  }

  void _restart() {
    setState(() {
      _future = _buildQuestions();
      _missed.clear();
      _index = 0;
      _score = 0;
      _selected = null;
      _finished = false;
    });
  }

  void _answer(_Question question, String option) {
    setState(() {
      _selected = option;
      if (option == question.item.romaji) {
        _score++;
      } else {
        _missed.add(question.item);
      }
    });
  }

  void _next(int total) {
    if (_index < total - 1) {
      setState(() {
        _index++;
        _selected = null;
      });
    } else {
      ProgressStore.instance.recordQuiz(widget.unit.id, _score, total);
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.unit.title)),
      body: FutureBuilder<List<_Question>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final questions = snapshot.data!;
          return _finished
              ? _buildResult(questions.length)
              : _buildQuestion(questions);
        },
      ),
    );
  }

  Widget _buildQuestion(List<_Question> questions) {
    final question = questions[_index];
    final answered = _selected != null;
    final isLast = _index == questions.length - 1;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Pregunta ${_index + 1} de ${questions.length}',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: _index / questions.length,
          minHeight: 8,
        ),
        const SizedBox(height: 20),
        GradientCard(
          colors: const [AppColors.violet, AppColors.coral],
          child: Column(
            children: [
              const Text(
                '¿Cómo se lee este carácter?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Text(
                question.item.char,
                style: const TextStyle(
                  fontSize: 96,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildOption(question, option),
          ),
        if (answered) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: () => _next(questions.length),
              child: Text(isLast ? 'Ver resultado' : 'Siguiente'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOption(_Question question, String option) {
    final theme = Theme.of(context);
    final answered = _selected != null;
    final isCorrect = option == question.item.romaji;
    final isWrongChoice = answered && option == _selected && !isCorrect;

    Color borderColor = theme.colorScheme.outlineVariant;
    Color fill = Colors.white;

    if (answered && isCorrect) {
      borderColor = AppColors.mint;
      fill = AppColors.mint.withValues(alpha: 0.15);
    }
    if (isWrongChoice) {
      borderColor = AppColors.coral;
      fill = AppColors.coral.withValues(alpha: 0.12);
    }

    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: answered ? null : () => _answer(question, option),
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Text(
            option,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult(int total) {
    final percent = total == 0 ? 0 : (_score * 100 / total).round();
    final passed = percent >= ProgressStore.passThreshold;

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
                '$_score / $total',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                '$percent % de aciertos',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          passed
              ? '¡Desbloqueaste la siguiente etapa!'
              : 'Repasa los caracteres que fallaste y vuelve a intentarlo. Necesitas ${ProgressStore.passThreshold} %.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.ink),
        ),
        if (_missed.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Para repasar',
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _missed)
                Chip(label: Text('${c.char}  ${c.romaji}')),
            ],
          ),
        ],
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: _restart,
            child: const Text('Repetir evaluación'),
          ),
        ),
      ],
    );
  }
}
