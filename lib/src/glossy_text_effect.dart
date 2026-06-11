import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Describes how a `GlossyText` paints its glyphs: the vertical gradient
/// fill, an optional outline stroke, and optional shadows.
///
/// The signature "candy" look is a glyph-hugging outline plus a vertical
/// gradient with a light highlight band near the top of the glyphs and a
/// fainter reflected-light band near the bottom — the way hard candy or
/// glossy plastic catches light.
///
/// Use one of the bundled presets ([pink], [gold], [silver], [grape],
/// [ocean], [lime], [tangerine], [mint]), derive a matching effect from any
/// brand color with [GlossyTextEffect.candy], or build a fully custom one
/// with the default constructor.
@immutable
class GlossyTextEffect {
  /// Creates a fully custom effect.
  const GlossyTextEffect({
    required this.gradient,
    this.strokeColor,
    this.strokeWidth = 2.5,
    this.shadows,
  }) : assert(strokeWidth >= 0, 'strokeWidth must be >= 0');

  /// Derives a candy effect from a single [base] color.
  ///
  /// The highlight and reflected-light bands are computed by lifting the
  /// lightness of [base] in HSL space, so any reasonably saturated color
  /// produces a coherent glossy ramp. The outline defaults to [base] itself.
  factory GlossyTextEffect.candy(
    Color base, {
    Color? strokeColor,
    double strokeWidth = 2.5,
    List<Shadow>? shadows,
  }) {
    final hsl = HSLColor.fromColor(base);
    Color lift(double amount) => hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
    return GlossyTextEffect(
      strokeColor: strokeColor ?? base,
      strokeWidth: strokeWidth,
      shadows: shadows,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lift(0.12), // top edge
          lift(0.26), // top highlight band
          base,
          base,
          lift(0.24), // bottom reflected-light band
          lift(0.05), // bottom edge
        ],
        stops: candyStops,
      ),
    );
  }

  /// Gradient stops used by the candy presets, expressed as fractions of the
  /// line box: a thin top edge, the top highlight band, the solid body, and
  /// the reflected band near the bottom.
  static const List<double> candyStops = [0.07, 0.14, 0.30, 0.70, 0.84, 0.95];

  /// The gradient painted inside the glyphs (top to bottom by convention,
  /// but any [Gradient] works).
  final Gradient gradient;

  /// Outline color. When null (or [strokeWidth] is 0) no outline is drawn.
  final Color? strokeColor;

  /// Stroke width in logical pixels, centered on the glyph edge — so half of
  /// it shows outside the fill. Tuned for ~50px text; scale it with your
  /// font size.
  final double strokeWidth;

  /// Optional shadows painted beneath the outline and fill.
  final List<Shadow>? shadows;

  /// Hot pink candy — the original treatment this package was extracted
  /// from (a streak counter in a skin-care diary).
  static const GlossyTextEffect pink = GlossyTextEffect(
    strokeColor: Color(0xFFE6307D),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFEE649C),
        Color(0xFFF899BD),
        Color(0xFFE6307D),
        Color(0xFFE6307D),
        Color(0xFFF699BC),
        Color(0xFFE73F86),
      ],
      stops: candyStops,
    ),
  );

  /// Polished gold.
  static const GlossyTextEffect gold = GlossyTextEffect(
    strokeColor: Color(0xFFC28A12),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFEFC75A),
        Color(0xFFFBEDA6),
        Color(0xFFE3A82A),
        Color(0xFFD9991F),
        Color(0xFFF4D97E),
        Color(0xFFB97F10),
      ],
      stops: candyStops,
    ),
  );

  /// Brushed silver / chrome.
  static const GlossyTextEffect silver = GlossyTextEffect(
    strokeColor: Color(0xFF88919D),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFD7DDE3),
        Color(0xFFF5F8FB),
        Color(0xFFB3BBC6),
        Color(0xFFA3ACB8),
        Color(0xFFE9EDF1),
        Color(0xFF8E97A3),
      ],
      stops: candyStops,
    ),
  );

  /// Purple grape candy, derived via [GlossyTextEffect.candy].
  static final GlossyTextEffect grape =
      GlossyTextEffect.candy(const Color(0xFF8E44E0));

  /// Blue ocean candy, derived via [GlossyTextEffect.candy].
  static final GlossyTextEffect ocean =
      GlossyTextEffect.candy(const Color(0xFF2D8CF0));

  /// Green lime candy, derived via [GlossyTextEffect.candy].
  static final GlossyTextEffect lime =
      GlossyTextEffect.candy(const Color(0xFF4FAE2E));

  /// Orange tangerine candy, derived via [GlossyTextEffect.candy].
  static final GlossyTextEffect tangerine =
      GlossyTextEffect.candy(const Color(0xFFF2811D));

  /// Teal mint candy, derived via [GlossyTextEffect.candy].
  static final GlossyTextEffect mint =
      GlossyTextEffect.candy(const Color(0xFF1FB597));

  /// Returns a copy of this effect with the given fields replaced.
  GlossyTextEffect copyWith({
    Gradient? gradient,
    Color? strokeColor,
    double? strokeWidth,
    List<Shadow>? shadows,
  }) {
    return GlossyTextEffect(
      gradient: gradient ?? this.gradient,
      strokeColor: strokeColor ?? this.strokeColor,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      shadows: shadows ?? this.shadows,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GlossyTextEffect &&
        other.gradient == gradient &&
        other.strokeColor == strokeColor &&
        other.strokeWidth == strokeWidth &&
        listEquals(other.shadows, shadows);
  }

  @override
  int get hashCode => Object.hash(
        gradient,
        strokeColor,
        strokeWidth,
        shadows == null ? null : Object.hashAll(shadows!),
      );
}
