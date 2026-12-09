import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/stroke_data.dart';
import '../quiz/lesson_evaluation_page.dart' show scoreColor;
import 'writing_pad.dart';

// Un carácter (o par, como きゃ) a escribir, con una pista corta.
class WritingTarget {
  const WritingTarget(this.text, this.hint);

  final String text;
  final String hint;
}

class _Step {
  const _Step(this.target, this.part, this.parts, this.data);

  final WritingTarget target;
  final int part;
  final int parts;
  final StrokeChar data;
}

class WritingPracticePage extends StatefulWidget {
  const WritingPracticePage({
    super.key,
    required this.title,
    required this.targets,
  });

  final String title;
  final List<WritingTarget> targets;

  @override
  State<WritingPracticePage> createState() => _WritingPracticePageState();
}

class _WritingPracticePageState extends State<WritingPracticePage> {
  late Future<List<_Step>> _steps;

  int _index = 0;
  // 0: con guía, 1: de memoria.
  int _round = 0;
  int _strokes = 0;
  int _mistakes = 0;
  int _hints = 0;

  @override
  void initState() {
    super.initState();
    _steps = _load();
  }

  // Un par como きゃ se escribe como dos pasos, uno por carácter.
  Future<List<_Step>> _load() async {
    const repo = StrokeRepository();
    final steps = <_Step>[];
    for (final target in widget.targets) {
      final chars = target.text.runes.map(String.fromCharCode).toList();
      for (var i = 0; i < chars.length; i++) {
        final data = await repo.load(chars[i]);
        if (data != null) {
          steps.add(_Step(target, i + 1, chars.length, data));
        }
      }
    }
    return steps;
  }

  void _restart() {
    setState(() {
      _index = 0;
      _round = 0;
      _strokes = 0;
      _mistakes = 0;
      _hints = 0;
    });
  }

  void _onComplete(PadResult result) {
    setState(() {
      _strokes += result.strokes;
      _mistakes += result.mistakes;
      _hints += result.hints;
      if (_round == 0) {
        _round = 1;
      } else {
        _round = 0;
        _index++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Escribir · ${widget.title}')),
      body: FutureBuilder<List<_Step>>(
        future: _steps,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final steps = snapshot.data!;
          if (steps.isEmpty) {
            return const Center(
              child: Text('Todavía no hay trazos para estos caracteres.'),
            );
          }
          if (_index >= steps.length) return _results(steps.length);
          return _practice(steps);
        },
      ),
    );
  }

  Widget _practice(List<_Step> steps) {
    final step = steps[_index];
    final done = _index * 2 + _round;
    final total = steps.length * 2;
    final label = _round == 0 ? 'Sigue la guía' : 'Ahora de memoria';
    final part =
        step.parts > 1 ? '  ·  parte ${step.part} de ${step.parts}' : '';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: done / total,
                minHeight: 8,
                color: AppColors.violet,
                backgroundColor: const Color(0xFFE6E2EE),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              step.target.hint,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.violet,
              ),
            ),
            Text(
              '$label$part  ·  ${_index + 1} de ${steps.length}',
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: WritingPad(
                  key: ValueKey('$_index-$_round'),
                  data: step.data,
                  showGuide: _round == 0,
                  autoDemo: _round == 0,
                  onComplete: _onComplete,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _results(int count) {
    final percent = _strokes == 0
        ? 0
        : (100 * _strokes / (_strokes + _mistakes)).round();
    final color = scoreColor(percent);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$percent %',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const Text(
              'de trazos acertados a la primera',
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            Text(
              '$count caracteres  ·  $_strokes trazos\n'
              '$_mistakes errores  ·  $_hints pistas',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _restart,
              child: const Text('Repetir'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Terminar'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Trazos: KanjiVG, © Ulrich Apel (CC BY-SA 3.0)',
              style: TextStyle(fontSize: 11, color: Colors.black38),
            ),
          ],
        ),
      ),
    );
  }
}