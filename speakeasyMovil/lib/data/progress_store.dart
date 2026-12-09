import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/language/app_language.dart';

// Una entrada de repaso espaciado: en qué caja de Leitner está una tarjeta
// y qué día (días desde la época Unix) vuelve a tocar repasarla.
class _ReviewEntry {
  const _ReviewEntry({required this.box, required this.dueDay});

  final int box;
  final int dueDay;

  Map<String, int> toJson() => {'box': box, 'due': dueDay};

  factory _ReviewEntry.fromJson(Map<dynamic, dynamic> json) => _ReviewEntry(
    box: json['box'] as int,
    dueDay: json['due'] as int,
  );
}

class ProgressStore extends ChangeNotifier {
  ProgressStore._();

  static final ProgressStore instance = ProgressStore._();

  static const int passThreshold = 80;

  // Evaluación por lección: promedio mínimo y nota mínima por competencia.
  static const int passAverage = 80;
  static const int passMinimum = 60;

  // Repaso espaciado tipo Leitner: 6 cajas (0-5), mismos intervalos que la
  // web (en días) para que ambas plataformas se comporten igual.
  static const List<int> srsIntervalDays = [0, 1, 2, 4, 8, 16];

  // Cada idioma guarda su progreso con su propia clave.
  String get _storageKey => LanguageStore.instance.current.progressKey;

  final Set<String> _completedLessons = <String>{};
  final Map<String, int> _bestByUnit = <String, int>{};

  // lessonId -> {competencia: porcentaje} del mejor intento.
  final Map<String, Map<String, int>> _lessonEvals =
      <String, Map<String, int>>{};
  int _quizzesTaken = 0;

  // clave de la tarjeta (por ahora, el carácter) -> su entrada de repaso.
  final Map<String, _ReviewEntry> _srs = <String, _ReviewEntry>{};
  int _reviewsDone = 0;
  SharedPreferences? _prefs;

  int get completedLessons => _completedLessons.length;
  int get quizzesTaken => _quizzesTaken;
  int get reviewsDone => _reviewsDone;

  static int _today() =>
      DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  /// Una tarjeta sin repasar nunca, o cuyo día de repaso ya llegó, está pendiente.
  bool isReviewDue(String key) {
    final entry = _srs[key];
    return entry == null || entry.dueDay <= _today();
  }

  /// Caja actual (0 = nunca repasada). Solo para mostrarle el avance a la persona.
  int reviewBox(String key) => _srs[key]?.box ?? 0;

  /// Registra el resultado de repasar una tarjeta: si la sabía, sube una caja
  /// (máximo 5); si no, vuelve a la caja 1. El próximo repaso se agenda según
  /// [srsIntervalDays], igual que en la versión web.
  void gradeReview(String key, bool knewIt) {
    final current = _srs[key];
    final box = knewIt
        ? ((current?.box ?? 0) + 1).clamp(0, srsIntervalDays.length - 1)
        : 1;
    _srs[key] = _ReviewEntry(box: box, dueDay: _today() + srsIntervalDays[box]);
    _reviewsDone++;
    notifyListeners();
    _save();
  }

  int get bestPercent =>
      _bestByUnit.values.fold<int>(0, (best, p) => p > best ? p : best);

  int bestFor(String unitId) => _bestByUnit[unitId] ?? 0;

  bool isPassed(String unitId) => bestFor(unitId) >= passThreshold;

  /// Una etapa sin requisito siempre está abierta.
  bool isUnlocked(String? requiredUnitId) =>
      requiredUnitId == null || isPassed(requiredUnitId);

  bool isLessonDone(String id) => _completedLessons.contains(id);

  /// Notas por competencia del mejor intento, o null si nunca se evaluó.
  Map<String, int>? evalFor(String lessonId) => _lessonEvals[lessonId];

  bool isLessonEvalPassed(String lessonId) {
    final scores = _lessonEvals[lessonId];
    return scores != null && passesRule(scores);
  }

  static double _average(Map<String, int> scores) {
    if (scores.isEmpty) return 0;
    return scores.values.fold<int>(0, (a, b) => a + b) / scores.length;
  }

  /// Aprueba con promedio >= 80 % y ninguna competencia bajo 60 %.
  static bool passesRule(Map<String, int> scores) {
    if (scores.isEmpty) return false;
    final minimum = scores.values.reduce((a, b) => a < b ? a : b);
    return _average(scores) >= passAverage && minimum >= passMinimum;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;

    // Al cambiar de idioma se parte de cero y se lee el progreso de ese idioma.
    _completedLessons.clear();
    _bestByUnit.clear();
    _lessonEvals.clear();
    _quizzesTaken = 0;
    _srs.clear();
    _reviewsDone = 0;

    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      notifyListeners();
      return;
    }

    final data = jsonDecode(raw) as Map<String, dynamic>;

    _completedLessons
      ..clear()
      ..addAll((data['lessons'] as List? ?? []).cast<String>());

    _bestByUnit
      ..clear()
      ..addAll((data['best'] as Map? ?? {}).cast<String, int>());

    _lessonEvals.clear();
    final evals = data['evals'] as Map? ?? {};
    for (final entry in evals.entries) {
      _lessonEvals[entry.key as String] = Map<String, int>.from(
        entry.value as Map,
      );
    }

    _quizzesTaken = data['quizzes'] as int? ?? 0;

    _srs.clear();
    final srs = data['srs'] as Map? ?? {};
    for (final entry in srs.entries) {
      _srs[entry.key as String] = _ReviewEntry.fromJson(
        entry.value as Map<dynamic, dynamic>,
      );
    }
    _reviewsDone = data['reviews'] as int? ?? 0;

    notifyListeners();
  }

  void completeLesson(String id) {
    if (_completedLessons.add(id)) {
      notifyListeners();
      _save();
    }
  }

  void recordQuiz(String unitId, int score, int total) {
    final percent = total == 0 ? 0 : (score * 100 / total).round();
    _quizzesTaken++;
    if (percent > bestFor(unitId)) {
      _bestByUnit[unitId] = percent;
    }
    notifyListeners();
    _save();
  }

  /// Guarda el intento solo si su promedio mejora al anterior.
  void recordLessonEvaluation(String lessonId, Map<String, int> scores) {
    _quizzesTaken++;
    final current = _lessonEvals[lessonId];
    if (current == null || _average(scores) > _average(current)) {
      _lessonEvals[lessonId] = Map<String, int>.from(scores);
    }
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    final prefs = _prefs;
    if (prefs == null) return;

    final data = {
      'lessons': _completedLessons.toList(),
      'best': _bestByUnit,
      'evals': _lessonEvals,
      'quizzes': _quizzesTaken,
      'srs': _srs.map((key, entry) => MapEntry(key, entry.toJson())),
      'reviews': _reviewsDone,
    };
    await prefs.setString(_storageKey, jsonEncode(data));
  }
}
