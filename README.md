<p align="center">
  <img src="https://raw.githubusercontent.com/dokind/glossy_text/main/screenshots/banner.png" alt="glossy_text" width="720"/>
</p>

<p align="center">
  <a href="https://pub.dev/packages/glossy_text"><img src="https://img.shields.io/pub/v/glossy_text.svg" alt="pub package"></a>
  <a href="https://github.com/dokind/glossy_text/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-purple.svg" alt="license: MIT"></a>
</p>

Glossy, candy-style text for Flutter. Each glyph gets an outline stroke that
hugs its edge and a vertical gradient fill with a light highlight band near
the top and a fainter reflected-light band near the bottom — the way hard
candy or glossy plastic catches light. Optionally, an animated light sweep
shimmers across the glyphs.

A flat colored `Text` reads much lighter than a designer's "candy" mock.
This package recreates the treatment with plain Flutter primitives — no
shaders to bundle, no images, works everywhere Flutter renders text.

<p align="center">
  <img src="https://raw.githubusercontent.com/dokind/glossy_text/main/screenshots/shimmer.gif" alt="animated shimmer" width="420"/>
</p>

## Quick start

```yaml
dependencies:
  glossy_text: ^0.1.0
```

```dart
import 'package:glossy_text/glossy_text.dart';

GlossyText(
  '128',
  style: TextStyle(fontSize: 64, fontWeight: FontWeight.w800),
)
```

That's it — the default effect is the hot-pink candy treatment. Pass
`shimmer: true` for the animated light sweep.

## Presets

<p align="center">
  <img src="https://raw.githubusercontent.com/dokind/glossy_text/main/screenshots/presets.png" alt="presets" width="640"/>
</p>

```dart
GlossyText('Candy', effect: GlossyTextEffect.gold)
```

`pink`, `gold`, `silver`, `grape`, `ocean`, `lime`, `tangerine`, `mint`.

The metallic presets hold up nicely on dark backgrounds:

<p align="center">
  <img src="https://raw.githubusercontent.com/dokind/glossy_text/main/screenshots/dark.png" alt="gold and silver on dark" width="440"/>
</p>

## One color in, candy out

`GlossyTextEffect.candy()` derives the whole treatment — outline, highlight
band, body, reflected band — from a single color, by lifting its lightness in
HSL space. Hand it your brand color and you're done:

```dart
GlossyText(
  'Sweet!',
  effect: GlossyTextEffect.candy(Color(0xFF8E44E0)),
  shimmer: true,
)
```

<p align="center">
  <img src="https://raw.githubusercontent.com/dokind/glossy_text/main/screenshots/candy.png" alt="candy factory" width="520"/>
</p>

## Full control

Every layer is configurable:

```dart
GlossyText(
  'Custom',
  style: TextStyle(fontSize: 56, fontWeight: FontWeight.w800),
  effect: GlossyTextEffect(
    strokeColor: Color(0xFF0E7490),
    strokeWidth: 3,
    shadows: [Shadow(color: Color(0x550E7490), blurRadius: 12, offset: Offset(0, 4))],
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [/* your ramp */],
      stops: GlossyTextEffect.candyStops, // or your own
    ),
  ),
  shimmer: true,
  shimmerColor: Color(0x8CFFFFFF),
  shimmerDuration: Duration(milliseconds: 2400),
)
```

## How it works

`GlossyText` stacks up to four `Text` layers sharing one `TextStyle`, so they
stay aligned glyph-for-glyph:

1. **Shadow pass** (optional) — transparent fill, shadows only.
2. **Stroke pass** — `foreground` paint in stroke mode, centered on the glyph
   edge, so half the stroke shows outside the fill.
3. **Fill pass** — the same text under a `ShaderMask` (`BlendMode.srcIn`)
   that replaces the glyph pixels with the gradient.
4. **Sheen pass** (optional) — a diagonal light band swept across the glyphs
   by an `AnimationController`, masked to the glyphs the same way.

Accessibility: screen readers see the text exactly once (the duplicate
layers are excluded from semantics), and `semanticsLabel` lets you override
it — e.g. `GlossyText('128', semanticsLabel: '128 day streak')`.

## Tips

- Chunky rounded fonts (Baloo, Nunito, Fredoka, Averta) sell the candy look
  best. The screenshots use [Baloo 2](https://fonts.google.com/specimen/Baloo+2).
- `strokeWidth` is in logical pixels and tuned for ~50 px text; scale it with
  your font size (`copyWith(strokeWidth: ...)`).
- The gradient spans the full line box, not the glyph bounds. With unusual
  line heights, tweak the stops (`candyStops` is a good starting point).

## Example app

The [example](example/) is a small showcase: the original streak counter
this effect was extracted from, the preset gallery, and a live "candy lab"
with hue/stroke sliders and a shimmer toggle.

```bash
cd example
flutter run
```

## Origin

Extracted from a production e-commerce app, where a designer's Figma mock of
a streak counter had this glossy treatment and a flat pink `Text` just
didn't look right.

## License

[MIT](LICENSE)
