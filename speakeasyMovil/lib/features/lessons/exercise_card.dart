import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../core/audio/tts_service.dart';
import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/speak_button.dart';
import '../../data/models/lesson_content.dart';
import 'speak_exercise.dart';

// Quita espacios y signos para comparar lo escrito sin cambiar la escritura.
String _clean(String text) {
  return text.replaceAll(RegExp(r'[\s。、！？!?.,・「」]'), '');
}

class ExerciseCard extends StatefulWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.solved,
    required this.onSolved,
    this.onAttempt,
    this.evaluation = false,
  });

  final Exercise exercise;
  final bool solved;
  final VoidCallback onSolved;

  // Avisa cada intento: true si acertó, false si falló.
  final ValueChanged<bool>? onAttempt;

  // En evaluación no se muestran pistas.
  final bool evaluation;

  @override
  State<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<ExerciseCard> {
  final TextEditingController _controller = TextEditingController();
  final Set<int> _wrongOptions = <int>{};
  final List<String> _built = <String>[];
  String? _feedback;
  bool _feedbackIsError = false;
  bool _selfChecked = false;
  bool _showHint = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _label {
    switch (widget.exercise.type) {
      case ExerciseType.choice:
        return 'Elige la opción correcta';
      case ExerciseType.listen:
        return 'Escucha y elige';
      case ExerciseType.romaji:
        return 'Escribe en romaji';
      case ExerciseType.write:
        return widget.exercise.audio != null
            ? 'Escribe lo que escuchas'
            : 'Escribe en ${LanguageStore.instance.current.adjective}';
      case ExerciseType.tiles:
        return 'Ordena las piezas';
      case ExerciseType.speak:
        return 'Habla en voz alta';
    }
  }

  List<String> get _availableTiles {
    final pool = List<String>.from(widget.exercise.tiles);
    for (final tile in _built) {
      pool.remove(tile);
    }
    return pool;
  }

  void _showFeedback(String text, {required bool error}) {
    setState(() {
      _feedback = text;
      _feedbackIsError = error;
    });
  }

  void _wrong(String message) {
    widget.onAttempt?.call(false);
    _showFeedback(message, error: true);
  }

  void _solve({bool counts = true}) {
    if (counts) widget.onAttempt?.call(true);
    _showFeedback('¡Correcto!', error: false);
    widget.onSolved();
  }

  void _checkChoice(int index) {
    if (index == widget.exercise.answerIndex) {
      _solve();
    } else {
      setState(() => _wrongOptions.add(index));
      _wrong('Casi. Prueba otra opción.');
    }
  }

  void _checkRomaji() {
    final typed = _controller.text.trim().toLowerCase();
    if (typed == widget.exercise.answerText) {
      _solve();
    } else {
      _wrong('Revisa la escritura en romaji.');
    }
  }

  void _checkWrite() {
    final typed = _clean(_controller.text);
    final ok = typed.isNotEmpty &&
        widget.exercise.accepted.any((answer) => _clean(answer) == typed);
    if (ok) {
      _solve();
    } else {
      _wrong('No coincide. Revisa la escritura.');
    }
  }

  void _checkTiles() {
    if (listEquals(_built, widget.exercise.answerTiles)) {
      _solve();
    } else {
      _wrong('Ese orden no es correcto. Intenta otra vez.');
    }
  }

  List<Widget> _optionButtons(Exercise exercise) {
    return [
      for (final entry in exercise.options.asMap().entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: OutlinedButton(
            onPressed: _wrongOptions.contains(entry.key)
                ? null
                : () => _checkChoice(entry.key),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              alignment: Alignment.centerLeft,
              foregroundColor: AppColors.ink,
              disabledForegroundColor: AppColors.coral,
            ),
            child: Text(entry.value, style: const TextStyle(fontSize: 16)),
          ),
        ),
    ];
  }

  List<Widget> _body(Exercise exercise) {
    switch (exercise.type) {
      case ExerciseType.choice:
        return [
          if (exercise.passage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.violet.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                exercise.passage!,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.5,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            exercise.question ?? '',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          ..._optionButtons(exercise),
        ];

      case ExerciseType.listen:
        return [
          Center(child: _ListenButton(text: exercise.audio ?? '')),
          const SizedBox(height: 12),
          Text(
            exercise.question ?? '¿Qué dice la frase?',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          ..._optionButtons(exercise),
        ];

      case ExerciseType.romaji:
        return [
          _PromptWithAudio(text: exercise.prompt ?? '', fontSize: 36),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Escribe en romaji',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _checkRomaji(),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _checkRomaji,
            child: const Text('Comprobar'),
          ),
        ];

      case ExerciseType.write:
        final hintAllowed = exercise.hint != null && !widget.evaluation;
        return [
          if (exercise.audio != null) ...[
            Center(child: _ListenButton(text: exercise.audio!)),
            const SizedBox(height: 12),
          ],
          Text(
            exercise.prompt ?? '',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: 'Escribe en ${LanguageStore.instance.current.adjective}',
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _checkWrite(),
          ),
          if (hintAllowed && _showHint)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Pista: ${exercise.hint}',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: AppColors.violet,
                ),
              ),
            ),
          if (hintAllowed && !_showHint)
            TextButton(
              onPressed: () => setState(() => _showHint = true),
              child: const Text('Ver pista'),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _checkWrite,
            child: const Text('Comprobar'),
          ),
        ];

      case ExerciseType.speak:
        return [
          SpeakExercise(
            ja: exercise.prompt ?? '',
            romaji: exercise.romaji ?? '',
            translation: exercise.translation ?? '',
            onSolved: (verified) {
              _selfChecked = !verified;
              if (!verified) widget.onAttempt?.call(false);
              _solve(counts: verified);
            },
          ),
        ];

      case ExerciseType.tiles:
        return [
          Text(
            'Forma: ${exercise.prompt ?? ''}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD9D4E5), width: 2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in _built.asMap().entries)
                  ActionChip(
                    label: Text(
                      entry.value,
                      style: const TextStyle(fontSize: 20),
                    ),
                    onPressed: () =>
                        setState(() => _built.removeAt(entry.key)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tile in _availableTiles)
                ActionChip(
                  label: Text(tile, style: const TextStyle(fontSize: 20)),
                  onPressed: () => setState(() => _built.add(tile)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _checkTiles,
            child: const Text('Comprobar'),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.solved) {
      final self = widget.exercise.type == ExerciseType.speak && _selfChecked;
      final color = self ? AppColors.violet : AppColors.mint;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(
              self ? Icons.person_outline : Icons.check_circle,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                self ? '$_label: autoevaluado' : '$_label: resuelto',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.exercise.skill.label} · $_label'.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.violet,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          ..._body(widget.exercise),
          if (_feedback != null) ...[
            const SizedBox(height: 10),
            Text(
              _feedback!,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _feedbackIsError ? AppColors.coral : AppColors.mint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ListenButton extends StatelessWidget {
  const _ListenButton({required this.text});

  final String text;

  Future<void> _play(BuildContext context) async {
    final ok = await TtsService.instance.speak(text);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LanguageStore.instance.current.noVoiceMessage),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _play(context),
      icon: const Icon(Icons.volume_up),
      label: const Text('Escuchar'),
    );
  }
}

class _PromptWithAudio extends StatelessWidget {
  const _PromptWithAudio({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        SpeakButton(text: text),
      ],
    );
  }
}
