# Changelog

## 0.1.0

Initial release.

- `GlossyText` widget: outline stroke + vertical gradient fill with highlight
  and reflected-light bands, built from stacked `Text` layers that stay
  glyph-aligned.
- `GlossyTextEffect` with const presets (`pink`, `gold`, `silver`) and
  color-derived presets (`grape`, `ocean`, `lime`, `tangerine`, `mint`).
- `GlossyTextEffect.candy(color)` — derive a full glossy ramp from any single
  color in HSL space.
- Optional animated shimmer sweep (`shimmer: true`) with configurable color
  and cycle duration.
- Optional shadows, accessibility label, `DefaultTextStyle` merging.
