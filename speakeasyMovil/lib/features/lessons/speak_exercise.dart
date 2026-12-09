import 'package:flutter/material.dart';

import '../../core/speech/japanese_match.dart';
import '../../core/speech/phrase_variants.dart';
import '../../core/speech/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/speak_button.dart';

class SpeakExercise extends StatefulWidget {
  const SpeakExercise({
    super.key,
    required this.ja,
    required this.romaji,
    required this.translation,
    required this.onSolved,
  });

  final String ja;
  final String romaji;
  final String translation;

  // true si lo validó el reconocedor, false si se autoevaluó.
  final void Function(bool verified) onSolved;

  @override
  State<SpeakExercise> createState() => _SpeakExerciseState();
}

class _SpeakExerciseState extends State<SpeakExercise> {
  bool _listening = false;
  bool _finished = false;
  int _attempts = 0;
  List<String> _candidates = [];
  String _heard = '';
  String? _message;
  String? _problem;

  @override
  void dispose() {
    SpeechService.instance.stop();
    super.dispose();
  }

  Future<void> _start() async {
    final problem = await SpeechService.instance.prepare();
    if (!mounted) return;
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    setState(() {
      _listening = true;
      _finished = false;
      _candidates = [];
      _heard = '';
      _message = null;
      _problem = null;
    });
    SpeechService.instance.listen(
      onText: (candidates, isFinal) {
        if (!mounted) return;
        setState(() {
          _candidates = candidates;
          _heard = candidates.first;
        });
        if (isFinal) _evaluate();
      },
      onEnd: () {
        if (!mounted || _finished) return;
        _evaluate();
      },
    );
  }

  void _evaluate() {
    if (_finished) return;
    _finished = true;

    final spoken = _candidates.where((c) => normalizeText(c).isNotEmpty).toList();
    if (spoken.isEmpty) {
      _attempts++;
      setState(() {
        _listening = false;
        _message = _heard.isEmpty
            ? 'No escuché nada. Intenta otra vez.'
            : 'Escuché "$_heard", pero no pude compararlo.';
      });
      return;
    }

    final result = bestMatch(spoken, acceptedPhrases(widget.ja));
    if (result.score >= kPassSimilarity) {
      widget.onSolved(true);
      return;
    }

    _attempts++;
    setState(() {
      _listening = false;
      _heard = result.heard;
      _message = 'No coincide del todo.';
    });
  }

  void _cancel() {
    _finished = true;
    SpeechService.instance.stop();
    setState(() => _listening = false);
  }

  @override
  Widget build(BuildContext context) {
    final showNotice = !_listening && (_problem != null || _message != null);
    final canSelfCheck = !_listening && (_attempts > 0 || _problem != null);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                widget.ja,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            SpeakButton(text: widget.ja),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          widget.romaji,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: AppColors.violet,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.translation,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 14),
        if (_listening) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(
            _heard.isEmpty ? 'Escuchando… di la frase' : 'Escuché: $_heard',
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: _cancel, child: const Text('Cancelar')),
        ] else
          FilledButton.icon(
            onPressed: _start,
            icon: const Icon(Icons.mic),
            label: Text(
              _attempts == 0 && _problem == null
                  ? 'Toca y di la frase'
                  : 'Intentar de nuevo',
            ),
          ),
        if (showNotice) ...[
          const SizedBox(height: 10),
          Text(
            _problem ?? _message!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.coral,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (_problem == null && _heard.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Escuché: $_heard',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppColors.ink),
            ),
            const SizedBox(height: 4),
            const Text(
              'Si crees que lo dijiste bien, el reconocedor pudo equivocarse.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ],
        if (canSelfCheck)
          TextButton(
            onPressed: () => widget.onSolved(false),
            child: const Text('Creo que lo dije bien (autoevaluar)'),
          ),
      ],
    );
  }
}
