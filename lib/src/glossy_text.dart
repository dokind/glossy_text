import 'package:flutter/widgets.dart';

import 'glossy_text_effect.dart';

/// Text with a glossy "candy" treatment: an outline stroke hugging each
/// glyph, a vertical gradient fill with highlight and reflected-light bands,
/// and an optional animated light sweep ([shimmer]).
///
/// The effect is built from stacked [Text] layers that share one
/// [TextStyle], so all layers line up glyph-for-glyph:
///
/// 1. Shadow pass (only if the effect defines shadows) — transparent fill,
///    shadows only.
/// 2. Stroke pass — `foreground` paint in stroke mode, centered on the glyph
///    edge, so half the stroke shows outside the fill.
/// 3. Fill pass — the same text under a [ShaderMask] (`srcIn`) that replaces
///    the glyph pixels with the effect's gradient.
/// 4. Sheen pass (only if [shimmer] is true) — a moving diagonal light band,
///    masked to the glyphs.
///
/// ```dart
/// GlossyText(
///   '128',
///   style: TextStyle(fontSize: 64, fontWeight: FontWeight.w800),
///   effect: GlossyTextEffect.candy(Colors.deepPurple),
///   shimmer: true,
/// )
/// ```
class GlossyText extends StatefulWidget {
  /// Creates glossy text.
  const GlossyText(
    this.text, {
    super.key,
    this.style,
    this.effect = GlossyTextEffect.pink,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
    this.shimmer = false,
    this.shimmerColor = const Color(0x8CFFFFFF),
    this.shimmerDuration = const Duration(milliseconds: 2400),
  });

  /// The string to display.
  final String text;

  /// Base text style (font, size, weight, spacing). Color, foreground and
  /// shadows on this style are ignored — the [effect] controls how glyphs
  /// are painted. Merged with the ambient [DefaultTextStyle].
  final TextStyle? style;

  /// The glossy treatment: gradient fill, outline and shadows.
  final GlossyTextEffect effect;

  /// How the text should be aligned horizontally.
  final TextAlign? textAlign;

  /// Maximum number of lines, forwarded to every [Text] layer.
  final int? maxLines;

  /// Overflow behavior, forwarded to every [Text] layer.
  final TextOverflow? overflow;

  /// Semantic label for accessibility; defaults to [text].
  final String? semanticsLabel;

  /// Whether to sweep an animated light band across the glyphs.
  final bool shimmer;

  /// Color of the shimmer band. Defaults to 55% white.
  final Color shimmerColor;

  /// Length of one shimmer cycle (sweep plus rest).
  final Duration shimmerDuration;

  @override
  State<GlossyText> createState() => _GlossyTextState();
}

class _GlossyTextState extends State<GlossyText>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(GlossyText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shimmer != widget.shimmer ||
        oldWidget.shimmerDuration != widget.shimmerDuration) {
      _syncController();
    }
  }

  void _syncController() {
    if (widget.shimmer) {
      (_controller ??= AnimationController(vsync: this))
        ..duration = widget.shimmerDuration
        ..repeat();
    } else {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Text _layer(TextStyle style, {String? semanticsLabel}) {
    return Text(
      widget.text,
      style: style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      semanticsLabel: semanticsLabel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effect = widget.effect;
    // Shadows from the ambient style would leak into every pass, so they are
    // cleared here; the effect's own shadows get a dedicated bottom pass.
    final base = DefaultTextStyle.of(context)
        .style
        .merge(widget.style)
        .copyWith(shadows: const []);
    final shadows = effect.shadows;
    final hasStroke = effect.strokeColor != null && effect.strokeWidth > 0;

    return Stack(
      alignment: Alignment.center,
      children: [
        if (shadows != null && shadows.isNotEmpty)
          ExcludeSemantics(
            child: _layer(
              base.copyWith(
                color: const Color(0x00000000),
                shadows: shadows,
              ),
            ),
          ),
        if (hasStroke)
          ExcludeSemantics(
            child: _layer(
              base.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = effect.strokeWidth
                  ..strokeJoin = StrokeJoin.round
                  ..color = effect.strokeColor!,
              ),
            ),
          ),
        ShaderMask(
          shaderCallback: (bounds) =>
              effect.gradient.createShader(Offset.zero & bounds.size),
          blendMode: BlendMode.srcIn,
          child: _layer(
            // Opaque base color — srcIn keeps only the gradient.
            base.copyWith(color: const Color(0xFFFFFFFF)),
            semanticsLabel: widget.semanticsLabel ?? widget.text,
          ),
        ),
        if (_controller != null)
          ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _controller!,
              builder: (context, child) {
                // Sweep during the first 60% of the cycle, rest after.
                final t = Curves.easeInOutSine.transform(
                  (_controller!.value / 0.6).clamp(0.0, 1.0),
                );
                final slide = -1.0 + 2.0 * t;
                return ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    begin: const Alignment(-1, -0.35),
                    end: const Alignment(1, 0.35),
                    colors: [
                      widget.shimmerColor.withAlpha(0),
                      widget.shimmerColor,
                      widget.shimmerColor.withAlpha(0),
                    ],
                    stops: const [0.30, 0.50, 0.70],
                    transform: _SlidingGradientTransform(slide),
                  ).createShader(Offset.zero & bounds.size),
                  blendMode: BlendMode.srcIn,
                  child: child,
                );
              },
              child: _layer(base.copyWith(color: const Color(0xFFFFFFFF))),
            ),
          ),
      ],
    );
  }
}

/// Translates the shimmer gradient horizontally by a fraction of the
/// text's width, so the band sweeps across the glyphs.
class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
  }
}
