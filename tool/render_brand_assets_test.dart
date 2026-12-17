// Renders launcher icon + splash PNGs from the in-app BrandLogoPainter so
// every surface shares one mark. Run: flutter test tool/render_brand_assets_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto_app/core/widgets/brand_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _render(String path, int size, void Function(Canvas canvas, Size size) paint) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  paint(canvas, Size.square(size.toDouble()));
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render brand assets', (tester) async {
    await tester.runAsync(() async {
      // Full-bleed square icon (OS applies its own mask).
      await _render('assets/images/app_icon.png', 1024, (c, s) {
        const BrandLogoPainter(cornerRadius: 0).paint(c, s);
      });
      // Android adaptive foreground: line only, inside the 66% safe zone.
      await _render('assets/images/app_icon_foreground.png', 1024, (c, s) {
        c.translate(s.width * 0.2, s.height * 0.2);
        const BrandLogoPainter(background: false, lineColor: Colors.white).paint(c, s * 0.6);
      });
      // Splash: rounded logo centred, transparent background (fits the
      // Android 12 circular mask).
      await _render('assets/images/splash_logo.png', 960, (c, s) {
        c.translate(s.width * 0.3, s.height * 0.3);
        const BrandLogoPainter().paint(c, s * 0.4);
      });
    });
  });
}
