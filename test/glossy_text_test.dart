import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glossy_text/glossy_text.dart';

Widget _wrap(Widget child) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  );
}

void main() {
  group('GlossyText', () {
    testWidgets('paints a stroke layer and a gradient fill layer',
        (tester) async {
      await tester.pumpWidget(_wrap(const GlossyText('128')));

      expect(find.text('128'), findsNWidgets(2));
      expect(find.byType(ShaderMask), findsOneWidget);

      final strokeText = tester.widget<Text>(find.text('128').first);
      final paint = strokeText.style!.foreground!;
      expect(paint.style, PaintingStyle.stroke);
      expect(paint.strokeWidth, GlossyTextEffect.pink.strokeWidth);
    });

    testWidgets('omits the stroke layer when the effect has no stroke',
        (tester) async {
      final effect = GlossyTextEffect.pink.copyWith(strokeWidth: 0);
      await tester.pumpWidget(_wrap(GlossyText('128', effect: effect)));

      expect(find.text('128'), findsOneWidget);
    });

    testWidgets('adds a shadow pass when the effect defines shadows',
        (tester) async {
      final effect = GlossyTextEffect.pink.copyWith(
        shadows: const [Shadow(blurRadius: 4, offset: Offset(0, 2))],
      );
      await tester.pumpWidget(_wrap(GlossyText('128', effect: effect)));

      // shadow + stroke + fill
      expect(find.text('128'), findsNWidgets(3));
    });

    testWidgets('shimmer adds an animated sheen layer and keeps animating',
        (tester) async {
      await tester.pumpWidget(_wrap(const GlossyText('128', shimmer: true)));

      // stroke + fill + sheen
      expect(find.text('128'), findsNWidgets(3));
      expect(find.byType(ShaderMask), findsNWidgets(2));

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('toggling shimmer off disposes the sheen layer',
        (tester) async {
      await tester.pumpWidget(_wrap(const GlossyText('7', shimmer: true)));
      expect(find.text('7'), findsNWidgets(3));

      await tester.pumpWidget(_wrap(const GlossyText('7')));
      expect(find.text('7'), findsNWidgets(2));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('exposes a single semantics label', (tester) async {
      await tester.pumpWidget(
        _wrap(const GlossyText('42', semanticsLabel: '42 day streak')),
      );

      expect(find.bySemanticsLabel('42 day streak'), findsOneWidget);
    });

    testWidgets('merges the ambient DefaultTextStyle', (tester) async {
      await tester.pumpWidget(_wrap(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 99),
          child: GlossyText('5'),
        ),
      ));

      final fill = tester.widget<Text>(find.text('5').last);
      expect(fill.style!.fontSize, 99);
    });
  });

  group('GlossyTextEffect', () {
    test('candy() derives a six-stop gradient and defaults stroke to base',
        () {
      const base = Color(0xFFE6307D);
      final effect = GlossyTextEffect.candy(base);

      expect(effect.strokeColor, base);
      final gradient = effect.gradient as LinearGradient;
      expect(gradient.colors, hasLength(6));
      expect(gradient.stops, GlossyTextEffect.candyStops);
      expect(gradient.colors[2], base);
      // Highlight band is lighter than the base.
      expect(
        HSLColor.fromColor(gradient.colors[1]).lightness,
        greaterThan(HSLColor.fromColor(base).lightness),
      );
    });

    test('candy() clamps lightness for already-bright colors', () {
      final effect = GlossyTextEffect.candy(const Color(0xFFFFFFFF));
      final gradient = effect.gradient as LinearGradient;
      for (final color in gradient.colors) {
        expect(HSLColor.fromColor(color).lightness, lessThanOrEqualTo(1.0));
      }
    });

    test('copyWith and equality', () {
      const a = GlossyTextEffect.pink;
      final b = a.copyWith();
      expect(b, equals(a));

      final c = a.copyWith(strokeWidth: 4);
      expect(c, isNot(equals(a)));
      expect(c.gradient, a.gradient);
    });
  });
}
