import 'dart:convert';
import 'dart:ui' show Offset;

import 'package:flutter/services.dart' show rootBundle;

// Lado del cuadro en el que vienen dibujados los trazos (formato KanjiVG).
const double kStrokeBox = 109;

// Trazos de un carácter; cada trazo es una lista de puntos en orden de dibujo.
class StrokeChar {
  const StrokeChar({required this.char, required this.strokes});

  final String char;
  final List<List<Offset>> strokes;
}

class StrokeRepository {
  const StrokeRepository();

  static const _path = 'assets/content/ja/strokes/strokes.json';
  static Future<Map<String, StrokeChar>>? _cache;

  // El archivo se lee una sola vez y se guarda en memoria.
  Future<Map<String, StrokeChar>> _all() {
    return _cache ??= rootBundle.loadString(_path).then(_parse);
  }

  static Map<String, StrokeChar> _parse(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final chars = json['chars'] as Map<String, dynamic>;
    return {
      for (final entry in chars.entries)
        entry.key: StrokeChar(
          char: entry.key,
          strokes: [
            for (final stroke in entry.value as List)
              _toPoints(stroke as List),
          ],
        ),
    };
  }

  // Los puntos vienen aplanados: [x1, y1, x2, y2, ...].
  static List<Offset> _toPoints(List flat) {
    return [
      for (var i = 0; i + 1 < flat.length; i += 2)
        Offset((flat[i] as num).toDouble(), (flat[i + 1] as num).toDouble()),
    ];
  }

  Future<StrokeChar?> load(String char) async => (await _all())[char];
}