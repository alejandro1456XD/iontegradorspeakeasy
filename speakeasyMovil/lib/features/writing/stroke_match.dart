import 'dart:math' as math;
import 'dart:ui' show Offset;

// Todas las medidas están en el cuadro de 109 unidades de los trazos.
const int _samples = 24;
const double _meanTolerance = 13;
const double _maxTolerance = 30;
const double _startTolerance = 22;

enum StrokeVerdict { ok, wrongOrder, reversed, tooShort, offTarget }

class StrokeCheck {
  const StrokeCheck(this.verdict, {this.matchedIndex});

  final StrokeVerdict verdict;

  // Solo en wrongOrder: el trazo de la plantilla con el que sí coincide.
  final int? matchedIndex;

  bool get isOk => verdict == StrokeVerdict.ok;
}

double pathLength(List<Offset> points) {
  var total = 0.0;
  for (var i = 1; i < points.length; i++) {
    total += (points[i] - points[i - 1]).distance;
  }
  return total;
}

// Reparte n puntos a igual distancia a lo largo del trazo.
List<Offset> resample(List<Offset> points, [int n = _samples]) {
  if (points.isEmpty) return List.filled(n, Offset.zero);
  final total = pathLength(points);
  if (total < 1e-6) return List.filled(n, points.first);

  final step = total / (n - 1);
  final out = <Offset>[points.first];
  var travelled = 0.0;
  var start = points.first;

  for (var i = 1; i < points.length; i++) {
    final end = points[i];
    var segment = (end - start).distance;
    while (segment > 0 &&
        travelled + segment >= step - 1e-9 &&
        out.length < n - 1) {
      final t = (step - travelled) / segment;
      start = start + (end - start) * t;
      out.add(start);
      segment = (end - start).distance;
      travelled = 0;
    }
    travelled += segment;
    start = end;
  }

  while (out.length < n) {
    out.add(points.last);
  }
  return out;
}

// Coincide si, punto a punto, el trazo queda cerca de la plantilla.
bool _matches(List<Offset> user, List<Offset> template) {
  final a = resample(user);
  final b = resample(template);
  var sum = 0.0;
  var worst = 0.0;
  for (var i = 0; i < _samples; i++) {
    final d = (a[i] - b[i]).distance;
    sum += d;
    worst = math.max(worst, d);
  }
  return sum / _samples <= _meanTolerance &&
      worst <= _maxTolerance &&
      (a.first - b.first).distance <= _startTolerance;
}

// Compara el trazo del usuario con el que toca ahora ([expected]).
StrokeCheck checkStroke({
  required List<Offset> user,
  required List<List<Offset>> template,
  required int expected,
}) {
  final target = template[expected];
  final minLength = math.max(4.0, pathLength(target) * 0.35);
  if (pathLength(user) < minLength) {
    return const StrokeCheck(StrokeVerdict.tooShort);
  }
  if (_matches(user, target)) return const StrokeCheck(StrokeVerdict.ok);
  if (_matches(user.reversed.toList(), target)) {
    return const StrokeCheck(StrokeVerdict.reversed);
  }
  for (var j = expected + 1; j < template.length; j++) {
    if (_matches(user, template[j])) {
      return StrokeCheck(StrokeVerdict.wrongOrder, matchedIndex: j);
    }
  }
  return const StrokeCheck(StrokeVerdict.offTarget);
}