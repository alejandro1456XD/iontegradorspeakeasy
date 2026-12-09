import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../../core/theme/app_theme.dart';

enum LessonKind { expressions, structured }

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.file,
    required this.icon,
    required this.colors,
    this.requiresUnit,
    this.kind = LessonKind.expressions,
    this.theoryIds = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final String file;
  final IconData icon;
  final List<Color> colors;
  final String? requiresUnit;
  final LessonKind kind;

  // Temas de la pestaña Teoría que acompañan a esta lección.
  final List<String> theoryIds;
}

const List<Lesson> _jaLessonCatalog = [
  Lesson(
    id: 'ja-lesson-01',
    title: 'Saludos y respuestas cortas',
    subtitle: 'Vocabulario, diálogo y ejercicios',
    file: 'leccion_01.json',
    icon: Icons.record_voice_over_outlined,
    colors: [AppColors.mint, AppColors.violet],
    requiresUnit: 'hira_basic',
    kind: LessonKind.structured,
  ),
  Lesson(
    id: 'ja-lesson-02',
    title: 'Gracias, disculpas y presentaciones',
    subtitle: 'Dakuten en frases de cortesía',
    file: 'leccion_02.json',
    icon: Icons.people_outline,
    colors: [AppColors.coral, AppColors.mint],
    requiresUnit: 'hira_dakuten',
    kind: LessonKind.structured,
  ),
  Lesson(
    id: 'ja-lesson-03',
    title: 'Yōon, pausas y expresiones cortas',
    subtitle: 'Yōon, sokuon y frases del día a día',
    file: 'leccion_03.json',
    icon: Icons.local_cafe_outlined,
    colors: [AppColors.violet, AppColors.coral],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
  ),
  Lesson(
    id: 'ja-lesson-04',
    title: 'Presentarte: quién eres',
    subtitle: 'Gramática, preguntas y práctica de habla',
    file: 'leccion_04.json',
    icon: Icons.badge_outlined,
    colors: [AppColors.violet, AppColors.mint],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
    theoryIds: ['particulas-wa-ga', 'desu-ka'],
  ),
  Lesson(
    id: 'ja-lesson-05',
    title: 'Gustos y comida',
    subtitle: 'Pedir, comer y dar las gracias',
    file: 'leccion_05.json',
    icon: Icons.ramen_dining,
    colors: [AppColors.coral, AppColors.violet],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
    theoryIds: ['particulas-wo-ni-de'],
  ),
  Lesson(
    id: 'ja-lesson-06',
    title: 'Comprar y números',
    subtitle: 'Precios, números y pagar',
    file: 'leccion_06.json',
    icon: Icons.shopping_bag_outlined,
    colors: [AppColors.mint, AppColors.coral],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
  ),
  Lesson(
    id: 'ja-lesson-07',
    title: 'Direcciones y lugares',
    subtitle: 'Preguntar dónde está algo',
    file: 'leccion_07.json',
    icon: Icons.map_outlined,
    colors: [AppColors.violet, AppColors.mint],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
    theoryIds: ['particulas-wo-ni-de'],
  ),
  Lesson(
    id: 'ja-lesson-08',
    title: 'Hora y días de la semana',
    subtitle: 'Horas, días, kanji y práctica de las 4 competencias',
    file: 'leccion_08.json',
    icon: Icons.schedule,
    colors: [AppColors.coral, AppColors.violet],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
    theoryIds: ['desu-ka', 'particulas-wo-ni-de'],
  ),
  Lesson(
    id: 'ja-lesson-09',
    title: 'Verbos en forma ます',
    subtitle: 'Acciones, kanji y práctica de las 4 competencias',
    file: 'leccion_09.json',
    icon: Icons.directions_run,
    colors: [AppColors.mint, AppColors.violet],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
    theoryIds: ['verbos-masu', 'particulas-wo-ni-de'],
  ),
  Lesson(
    id: 'ja-lesson-10',
    title: 'Pronunciación: largas, sokuon y yōon',
    subtitle: 'Sonidos que cambian el significado',
    file: 'leccion_10.json',
    icon: Icons.graphic_eq,
    colors: [AppColors.violet, AppColors.coral],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
  ),
  Lesson(
    id: 'ja-lesson-11',
    title: 'Katakana en la vida diaria',
    subtitle: 'Palabras de otros idiomas',
    file: 'leccion_11.json',
    icon: Icons.translate,
    colors: [AppColors.coral, AppColors.mint],
    requiresUnit: 'kata_dakuten',
    kind: LessonKind.structured,
  ),
  Lesson(
    id: 'ja-lesson-12',
    title: 'は y が: tema y sujeto',
    subtitle: 'Kanji y práctica de las 4 competencias',
    file: 'leccion_12.json',
    icon: Icons.menu_book_outlined,
    colors: [AppColors.violet, AppColors.coral],
    requiresUnit: 'hira_yoon',
    kind: LessonKind.structured,
    theoryIds: ['particulas-wa-ga'],
  ),
  Lesson(
    id: 'ja-coloquial-1',
    title: 'Coloquial básico 1',
    subtitle: 'Expresiones para el día a día',
    file: 'expresiones_01.json',
    icon: Icons.chat_bubble_outline,
    colors: [AppColors.violet, Color(0xFF9B7BFF)],
    requiresUnit: 'hira_basic',
  ),
];

const List<Lesson> _koLessonCatalog = [
  Lesson(
    id: 'ko-lesson-01',
    title: 'Saludos y respuestas cortas',
    subtitle: 'Vocabulario, diálogo y ejercicios',
    file: 'leccion_01.json',
    icon: Icons.record_voice_over_outlined,
    colors: [AppColors.mint, AppColors.violet],
    requiresUnit: 'ko_consonants',
    kind: LessonKind.structured,
  ),
  Lesson(
    id: 'ko-lesson-02',
    title: 'Presentarte: quién eres',
    subtitle: 'Gramática, preguntas y práctica de habla',
    file: 'leccion_02.json',
    icon: Icons.badge_outlined,
    colors: [AppColors.violet, AppColors.mint],
    requiresUnit: 'ko_consonants',
    kind: LessonKind.structured,
    theoryIds: ['particulas-eun-neun'],
  ),
  Lesson(
    id: 'ko-coloquial-1',
    title: 'Coloquial básico 1',
    subtitle: 'Expresiones para el día a día',
    file: 'expresiones_01.json',
    icon: Icons.chat_bubble_outline,
    colors: [AppColors.violet, Color(0xFF9B7BFF)],
    requiresUnit: 'ko_consonants',
  ),
];

// Lecciones del idioma activo.
List<Lesson> get lessonCatalog {
  switch (LanguageStore.instance.current.code) {
    case 'ko':
      return _koLessonCatalog;
    default:
      return _jaLessonCatalog;
  }
}
