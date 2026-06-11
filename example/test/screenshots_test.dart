// Renders the showcase scenes and writes PNGs into ../screenshots/.
// Run from the example directory:
//
//   flutter test test/screenshots_test.dart
//
// Shimmer frames for the README GIF land in ../screenshots/_frames/ and are
// assembled with ffmpeg (see ../tool/make_gif.sh).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glossy_text/glossy_text.dart';
import 'package:glossy_text_example/main.dart';

const _outDir = '../screenshots';
final _captureKey = UniqueKey();

Future<void> _loadFont() async {
  final data = File('assets/fonts/Baloo2-variable.ttf').readAsBytesSync();
  final loader = FontLoader('Baloo 2')
    ..addFont(Future.value(ByteData.view(data.buffer)));
  await loader.load();
}

Future<void> _pumpScene(
  WidgetTester tester,
  Widget child, {
  required Size size,
  Color background = const Color(0xFFFFF6F9),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _captureKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        // Baloo 2 everywhere: the test environment's default font renders
        // as tofu boxes.
        theme: ThemeData(useMaterial3: true, fontFamily: 'Baloo 2'),
        home: Scaffold(
          backgroundColor: background,
          body: Center(child: child),
        ),
      ),
    ),
  );
}

Future<void> _snap(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_captureKey));
  late final Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = data!.buffer.asUint8List();
  });
  File('$_outDir/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

void main() {
  setUpAll(_loadFont);

  testWidgets('banner', (tester) async {
    await _pumpScene(
      tester,
      GlossyText(
        'glossy_text',
        style: baloo(72),
        effect: GlossyTextEffect.pink.copyWith(strokeWidth: 3.5),
        shimmer: true,
      ),
      size: const Size(900, 220),
    );
    // Pump to mid-sweep so the sheen band sits on the glyphs.
    await tester.pump(const Duration(milliseconds: 720));
    await _snap(tester, 'banner');
    await tester.pumpWidget(Container());
  });

  testWidgets('streak', (tester) async {
    await _pumpScene(tester, const StreakDemo(), size: const Size(560, 340));
    await _snap(tester, 'streak');
  });

  testWidgets('presets', (tester) async {
    await _pumpScene(
      tester,
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: PresetGallery(),
      ),
      size: const Size(800, 520),
    );
    await _snap(tester, 'presets');
  });

  testWidgets('dark background', (tester) async {
    await _pumpScene(
      tester,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GlossyText('Legendary', style: baloo(54), effect: GlossyTextEffect.gold),
          const SizedBox(height: 24),
          GlossyText('+9999', style: baloo(54), effect: GlossyTextEffect.silver),
        ],
      ),
      size: const Size(560, 340),
      background: const Color(0xFF17181D),
    );
    await _snap(tester, 'dark');
  });

  testWidgets('candy factory', (tester) async {
    final colors = [
      const Color(0xFFE6307D),
      const Color(0xFFF2811D),
      const Color(0xFF4FAE2E),
      const Color(0xFF2D8CF0),
      const Color(0xFF8E44E0),
    ];
    await _pumpScene(
      tester,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final color in colors)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: GlossyText(
                'one color in, candy out',
                style: baloo(30),
                effect: GlossyTextEffect.candy(color, strokeWidth: 2),
              ),
            ),
        ],
      ),
      size: const Size(640, 360),
    );
    await _snap(tester, 'candy');
  });

  testWidgets('shimmer frames', (tester) async {
    await _pumpScene(
      tester,
      GlossyText(
        'Shimmer',
        style: baloo(64),
        effect: GlossyTextEffect.pink.copyWith(strokeWidth: 3),
        shimmer: true,
      ),
      size: const Size(560, 200),
    );
    const frameCount = 24;
    const cycle = Duration(milliseconds: 2400);
    for (var i = 0; i < frameCount; i++) {
      await tester.pump(cycle ~/ frameCount);
      await _snap(tester, '_frames/frame_${i.toString().padLeft(2, '0')}');
    }
    await tester.pumpWidget(Container());
  });
}
