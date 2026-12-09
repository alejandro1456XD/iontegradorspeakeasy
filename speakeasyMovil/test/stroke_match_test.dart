import 'package:flutter_test/flutter_test.dart';
import 'package:speakeasy/features/writing/stroke_match.dart';

void main() {
  const horizontal = [Offset(20, 50), Offset(60, 50), Offset(90, 50)];
  const vertical = [Offset(50, 20), Offset(50, 60), Offset(50, 90)];
  const template = [horizontal, vertical];

  test('el mismo trazo es correcto', () {
    final check =
        checkStroke(user: horizontal, template: template, expected: 0);
    expect(check.verdict, StrokeVerdict.ok);
  });

  test('un trazo algo movido todavía es correcto', () {
    final user = [for (final p in horizontal) p + const Offset(4, 5)];
    final check = checkStroke(user: user, template: template, expected: 0);
    expect(check.verdict, StrokeVerdict.ok);
  });

  test('dibujado al revés se detecta', () {
    final check = checkStroke(
      user: horizontal.reversed.toList(),
      template: template,
      expected: 0,
    );
    expect(check.verdict, StrokeVerdict.reversed);
  });

  test('un trazo que va después se detecta como orden incorrecto', () {
    final check = checkStroke(user: vertical, template: template, expected: 0);
    expect(check.verdict, StrokeVerdict.wrongOrder);
    expect(check.matchedIndex, 1);
  });

  test('un trazo lejos de la guía no coincide', () {
    final check = checkStroke(
      user: const [Offset(20, 100), Offset(90, 100)],
      template: template,
      expected: 0,
    );
    expect(check.verdict, StrokeVerdict.offTarget);
  });

  test('un trazo muy corto se avisa', () {
    final check = checkStroke(
      user: const [Offset(20, 50), Offset(25, 50)],
      template: template,
      expected: 0,
    );
    expect(check.verdict, StrokeVerdict.tooShort);
  });

  test('resample deja el primer y el último punto', () {
    final points = resample(const [Offset(0, 0), Offset(10, 0)], 5);
    expect(points.length, 5);
    expect(points.first, const Offset(0, 0));
    expect((points.last - const Offset(10, 0)).distance, lessThan(1e-6));
  });
}