import 'package:flutter/material.dart';

import '../../core/language/app_language.dart';
import '../home/home_page.dart';
import '../kana/kana_page.dart';
import '../lessons/lessons_page.dart';
import '../quiz/evaluate_page.dart';
import '../review/review_page.dart';
import '../theory/theory_page.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _go(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Al cambiar de idioma las pantallas se vuelven a crear y cargan su contenido.
      body: ListenableBuilder(
        listenable: LanguageStore.instance,
        builder: (context, _) => KeyedSubtree(
          key: ValueKey(LanguageStore.instance.current.code),
          child: IndexedStack(
            index: _index,
            children: [
              HomePage(onNavigate: _go),
              const KanaPage(),
              const TheoryPage(),
              const LessonsPage(),
              const EvaluatePage(),
              const ReviewPage(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.translate),
            label: 'Abecedarios',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            selectedIcon: Icon(Icons.lightbulb),
            label: 'Teoría',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Lecciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            label: 'Evaluar',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style),
            label: 'Repasar',
          ),
        ],
      ),
    );
  }
}
