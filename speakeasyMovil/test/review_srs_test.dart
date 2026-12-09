import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speakeasy/data/progress_store.dart';

// Repaso espaciado (caja de Leitner): misma regla que la versión web
// (box = ok ? min(5, box+1) : 1; due = hoy + SRS_DAYS[box]).
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProgressStore.instance.load();
  });

  test('una tarjeta nunca repasada está pendiente', () {
    expect(ProgressStore.instance.isReviewDue('x'), isTrue);
    expect(ProgressStore.instance.reviewBox('x'), 0);
  });

  test('acertar sube de caja y la saca del repaso de hoy', () {
    final store = ProgressStore.instance;

    store.gradeReview('あ', true);
    expect(store.reviewBox('あ'), 1);
    expect(store.isReviewDue('あ'), isFalse);

    store.gradeReview('あ', true);
    expect(store.reviewBox('あ'), 2);

    store.gradeReview('あ', true);
    expect(store.reviewBox('あ'), 3);
  });

  test('fallar siempre devuelve la tarjeta a la caja 1', () {
    final store = ProgressStore.instance;

    store.gradeReview('い', true);
    store.gradeReview('い', true);
    expect(store.reviewBox('い'), 2);

    store.gradeReview('い', false);
    expect(store.reviewBox('い'), 1);
  });

  test('la caja nunca pasa de 5', () {
    final store = ProgressStore.instance;

    for (var i = 0; i < 10; i++) {
      store.gradeReview('う', true);
    }
    expect(store.reviewBox('う'), 5);
  });

  test('el avance de repaso se guarda y se recupera', () async {
    final store = ProgressStore.instance;
    store.gradeReview('え', true);
    expect(store.reviewsDone, 1);

    await store.load();

    expect(store.reviewBox('え'), 1);
    expect(store.reviewsDone, 1);
  });
}
