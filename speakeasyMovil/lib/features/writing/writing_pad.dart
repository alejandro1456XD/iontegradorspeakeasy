import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/stroke_data.dart';
import 'stroke_match.dart';

class PadResult {
  const PadResult({
    required this.strokes,
    required this.mistakes,
    required this.hints,
  });

  final int strokes;
  final int mistakes;
  final int hints;
}

enum _Overlay { none, demo, hint }

// Cuadro donde se escribe un carácter trazo a trazo.
class WritingPad extends StatefulWidget {
  const WritingPad({
    super.key,
    required this.data,
    required this.onComplete,
    this.showGuide = true,
    this.autoDemo = false,
  });

  final StrokeChar data;
  final ValueChanged<PadResult> onComplete;

  // Muestra el carácter en gris y resalta el trazo que toca.
  final bool showGuide;

  // Reproduce el orden de trazos al abrir.
  final bool autoDemo;

  @override
  State<WritingPad> createState() => _WritingPadState();
}

class _WritingPadState extends State<WritingPad>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this);

  final List<List<Offset>> _done = [];
  List<Offset> _current = [];
  int _expected = 0;
  int _fails = 0;
  int _mistakes = 0;
  int _hints = 0;
  bool _finished = false;
  String _message = '';
  _Overlay _overlay = _Overlay.none;
  int _overlayIndex = 0;
  int _token = 0;

  List<List<Offset>> get _template => widget.data.strokes;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() => setState(() {}));
    if (widget.autoDemo) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _playDemo());
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _play(_Overlay kind, int millis) async {
    final token = ++_token;
    setState(() => _overlay = kind);
    _anim.duration = Duration(milliseconds: millis);
    await _anim.forward(from: 0);
    // Deja el dibujo a la vista un momento y lo quita.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted && token == _token) setState(() => _overlay = _Overlay.none);
  }

  void _stopOverlay() {
    _token++;
    _anim.stop();
    if (_overlay != _Overlay.none) _overlay = _Overlay.none;
  }

  void _playDemo() {
    if (_finished) return;
    _play(_Overlay.demo, 700 * _template.length);
  }

  void _showHint() {
    if (_finished) return;
    _hints++;
    _overlayIndex = _expected;
    _play(_Overlay.hint, 900);
  }

  void _reset() {
    if (_finished) return;
    _stopOverlay();
    setState(() {
      _done.clear();
      _current = [];
      _expected = 0;
      _fails = 0;
      _message = '';
    });
  }

  void _down(PointerDownEvent e, double scale) {
    if (_finished) return;
    _stopOverlay();
    setState(() {
      _message = '';
      _current = [e.localPosition / scale];
    });
  }

  void _move(PointerMoveEvent e, double scale) {
    if (_finished || _current.isEmpty) return;
    setState(() => _current.add(e.localPosition / scale));
  }

  void _up() {
    if (_finished || _current.isEmpty) return;
    final stroke = _current;
    // Un toque suelto no cuenta como trazo.
    if (stroke.length < 2) {
      setState(() => _current = []);
      return;
    }
    _judge(stroke);
  }

  void _judge(List<Offset> stroke) {
    final check = checkStroke(
      user: stroke,
      template: _template,
      expected: _expected,
    );
    final number = _expected + 1;
    var autoHint = false;

    setState(() {
      _current = [];
      switch (check.verdict) {
        case StrokeVerdict.ok:
          _done.add(stroke);
          _expected++;
          _fails = 0;
          _message = '';
        case StrokeVerdict.tooShort:
          _message = 'Trazo muy corto, inténtalo más largo.';
        case StrokeVerdict.reversed:
          _mistakes++;
          _fails++;
          _message = 'Va en el otro sentido (trazo $number).';
        case StrokeVerdict.wrongOrder:
          _mistakes++;
          _fails++;
          _message =
              'Ese trazo va después. Ahora toca el trazo $number.';
        case StrokeVerdict.offTarget:
          _mistakes++;
          _fails++;
          _message = 'No coincide con el trazo $number.';
      }
      if (_fails >= 3) {
        _fails = 0;
        autoHint = true;
      }
    });

    if (check.isOk && _expected >= _template.length) {
      _finish();
    } else if (autoHint) {
      _showHint();
    }
  }

  Future<void> _finish() async {
    _finished = true;
    setState(() => _message = '¡Bien!');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    widget.onComplete(
      PadResult(
        strokes: _template.length,
        mistakes: _mistakes,
        hints: _hints,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Deja sitio abajo para el mensaje y los botones.
        final room = constraints.hasBoundedHeight
            ? constraints.maxHeight - 120
            : constraints.maxWidth;
        final side = math.max(120.0, math.min(constraints.maxWidth, room));
        final scale = side / kStrokeBox;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: side,
                height: side,
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) => _down(e, scale),
                  onPointerMove: (e) => _move(e, scale),
                  onPointerUp: (_) => _up(),
                  onPointerCancel: (_) => setState(() => _current = []),
                  child: CustomPaint(
                    size: Size.square(side),
                    painter: _PadPainter(
                      template: _template,
                      done: _done,
                      current: _current,
                      showGuide: widget.showGuide && !_finished,
                      nextIndex: _expected,
                      overlay: _overlay,
                      overlayIndex: _overlayIndex,
                      progress: _anim.value,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: Center(
                child: Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _finished ? AppColors.mint : AppColors.coral,
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: _playDemo,
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('Ver orden'),
                ),
                TextButton.icon(
                  onPressed: _showHint,
                  icon: const Icon(Icons.lightbulb_outline),
                  label: const Text('Pista'),
                ),
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Borrar'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PadPainter extends CustomPainter {
  _PadPainter({
    required this.template,
    required this.done,
    required this.current,
    required this.showGuide,
    required this.nextIndex,
    required this.overlay,
    required this.overlayIndex,
    required this.progress,
  });

  final List<List<Offset>> template;
  final List<List<Offset>> done;
  final List<Offset> current;
  final bool showGuide;
  final int nextIndex;
  final _Overlay overlay;
  final int overlayIndex;
  final double progress;

  static const _guideColor = Color(0xFFDAD6E4);
  static const _gridColor = Color(0xFFE6E2EE);

  Paint _pen(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  // Curva suave que pasa por los puntos medios.
  Path _smooth(List<Offset> points, double scale) {
    final path = Path();
    if (points.isEmpty) return path;
    final p = [for (final o in points) o * scale];
    path.moveTo(p.first.dx, p.first.dy);
    if (p.length == 1) {
      path.lineTo(p.first.dx + 0.1, p.first.dy);
      return path;
    }
    for (var i = 1; i < p.length; i++) {
      final mid = (p[i - 1] + p[i]) / 2;
      path.quadraticBezierTo(p[i - 1].dx, p[i - 1].dy, mid.dx, mid.dy);
    }
    path.lineTo(p.last.dx, p.last.dy);
    return path;
  }

  // Primer tramo del trazo, según la fracción [f] de su largo.
  List<Offset> _partial(List<Offset> points, double f) {
    if (f >= 1) return points;
    final target = pathLength(points) * f;
    final out = <Offset>[points.first];
    var walked = 0.0;
    for (var i = 1; i < points.length; i++) {
      final seg = (points[i] - points[i - 1]).distance;
      if (walked + seg >= target) {
        final t = seg == 0 ? 0.0 : (target - walked) / seg;
        out.add(points[i - 1] + (points[i] - points[i - 1]) * t);
        return out;
      }
      out.add(points[i]);
      walked += seg;
    }
    return out;
  }

  void _number(Canvas canvas, Offset at, int n, double scale) {
    final tp = TextPainter(
      text: TextSpan(
        text: '$n',
        style: TextStyle(
          color: Colors.white,
          fontSize: 7 * scale,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final center = at * scale;
    canvas.drawCircle(center, 6 * scale, Paint()..color = AppColors.coral);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / kStrokeBox;
    final width = 5.5 * scale;

    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final grid = _pen(_gridColor, 1.2);
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      grid,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      grid,
    );
    canvas.drawRect(Offset.zero & size, _pen(_gridColor, 3));

    if (showGuide) {
      for (var i = 0; i < template.length; i++) {
        final isNext = i == nextIndex;
        final color =
            isNext ? AppColors.violet.withValues(alpha: 0.35) : _guideColor;
        canvas.drawPath(_smooth(template[i], scale), _pen(color, width));
      }
    }

    final ink = _pen(AppColors.ink, width);
    for (final stroke in done) {
      canvas.drawPath(_smooth(stroke, scale), ink);
    }
    if (current.isNotEmpty) {
      canvas.drawPath(_smooth(current, scale), _pen(AppColors.violet, width));
    }

    final overlayPen = _pen(AppColors.coral, width);
    if (overlay == _Overlay.hint && overlayIndex < template.length) {
      final stroke = template[overlayIndex];
      canvas.drawPath(_smooth(_partial(stroke, progress), scale), overlayPen);
    } else if (overlay == _Overlay.demo) {
      final t = progress * template.length;
      for (var i = 0; i < template.length; i++) {
        final f = (t - i).clamp(0.0, 1.0);
        if (f <= 0) break;
        final stroke = template[i];
        canvas.drawPath(_smooth(_partial(stroke, f), scale), overlayPen);
        _number(canvas, stroke.first, i + 1, scale);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PadPainter old) => true;
}