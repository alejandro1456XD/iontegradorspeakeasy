import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/content_error_view.dart';
import '../../core/widgets/gradient_card.dart';
import '../../core/widgets/speak_button.dart';
import '../../data/progress_store.dart';
import 'review_card.dart';

// Repaso espaciado (SRS) con tarjetas que se voltean, igual que en la
// versión web. Por ahora solo repasa caracteres de kana: el vocabulario de
// las lecciones usa dos modelos de contenido distintos (lecciones
// estructuradas y expresiones coloquiales) y juntarlos aquí es trabajo para
// una siguiente iteración, no algo que valga la pena apurar hoy.
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final Random _random = Random();
  static const int _maxCards = 15;

  late Future<List<ReviewCard>> _future;
  int _index = 0;
  int _right = 0;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _future = _buildSession();
  }

  Future<List<ReviewCard>> _buildSession() async {
    final pool = await loadReviewPool();
    final due = pool.where((c) => ProgressStore.instance.isReviewDue(c.key))
        .toList()
      ..shuffle(_random);
    return due.take(_maxCards).toList();
  }

  void _restart() {
    setState(() {
      _future = _buildSession();
      _index = 0;
      _right = 0;
      _flipped = false;
    });
  }

  void _flip() => setState(() => _flipped = !_flipped);

  void _grade(ReviewCard card, bool knewIt) {
    ProgressStore.instance.gradeReview(card.key, knewIt);
    setState(() {
      if (knewIt) _right++;
      _index++;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<ReviewCard>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ContentErrorView(
              message: 'No se pudo cargar el repaso.',
              error: snapshot.error,
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final cards = snapshot.data!;
          if (cards.isEmpty) return const _EmptyReview();
          if (_index >= cards.length) {
            return _ReviewResult(
              right: _right,
              total: cards.length,
              onRestart: _restart,
            );
          }

          return _ReviewSession(
            card: cards[_index],
            index: _index,
            total: cards.length,
            flipped: _flipped,
            onFlip: _flip,
            onGrade: (knewIt) => _grade(cards[_index], knewIt),
          );
        },
      ),
    );
  }
}

class _EmptyReview extends StatelessWidget {
  const _EmptyReview();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.mint,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'No tienes tarjetas pendientes.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Desbloquea una etapa nueva en Abecedarios o vuelve más tarde: el repaso te avisa justo antes de que olvides algo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewSession extends StatelessWidget {
  const _ReviewSession({
    required this.card,
    required this.index,
    required this.total,
    required this.flipped,
    required this.onFlip,
    required this.onGrade,
  });

  final ReviewCard card;
  final int index;
  final int total;
  final bool flipped;
  final VoidCallback onFlip;
  final ValueChanged<bool> onGrade;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Tarjeta ${index + 1} de $total',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: index / total, minHeight: 8),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: onFlip,
          child: GradientCard(
            colors: const [AppColors.violet, AppColors.coral],
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    card.front,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  if (flipped) ...[
                    const SizedBox(height: 10),
                    Text(
                      card.back,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      card.extra,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ] else
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        'Toca para voltear',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(child: SpeakButton(text: card.front)),
        if (flipped) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.coral,
                      side: const BorderSide(color: AppColors.coral),
                    ),
                    onPressed: () => onGrade(false),
                    child: const Text('Otra vez'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: () => onGrade(true),
                    child: const Text('Lo sé'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ReviewResult extends StatelessWidget {
  const _ReviewResult({
    required this.right,
    required this.total,
    required this.onRestart,
  });

  final int right;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : (right * 100 / total).round();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        GradientCard(
          colors: const [AppColors.mint, AppColors.violet],
          child: Column(
            children: [
              const Icon(
                Icons.auto_awesome_outlined,
                size: 56,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              Text(
                '$right / $total',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                '$percent % las sabías',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Las que marcaste "Otra vez" vuelven a aparecer pronto. Las que ya sabes tardan más cada vez en volver.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: AppColors.ink),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: onRestart,
            child: const Text('Otra tanda'),
          ),
        ),
      ],
    );
  }
}
