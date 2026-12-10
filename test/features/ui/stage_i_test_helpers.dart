import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/app/theme.dart';

Future<void> loadStageIFonts() async {
  final iconFile = File(
    'C:/src/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  if (iconFile.existsSync()) {
    final fontLoader = FontLoader('MaterialIcons');
    fontLoader.addFont(
      Future.value(ByteData.view(iconFile.readAsBytesSync().buffer)),
    );
    await fontLoader.load();
  }

  final robotoFile = File(
    'C:/src/flutter/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
  );
  final robotoBold = File(
    'C:/src/flutter/bin/cache/artifacts/material_fonts/roboto-bold.ttf',
  );
  final robotoMedium = File(
    'C:/src/flutter/bin/cache/artifacts/material_fonts/roboto-medium.ttf',
  );
  final segoeSym = File('C:/Windows/Fonts/seguisym.ttf');
  if (robotoFile.existsSync()) {
    final robotoLoader = FontLoader('Roboto');
    robotoLoader.addFont(
      Future.value(ByteData.view(robotoFile.readAsBytesSync().buffer)),
    );
    if (robotoBold.existsSync()) {
      robotoLoader.addFont(
        Future.value(ByteData.view(robotoBold.readAsBytesSync().buffer)),
      );
    }
    if (robotoMedium.existsSync()) {
      robotoLoader.addFont(
        Future.value(ByteData.view(robotoMedium.readAsBytesSync().buffer)),
      );
    }
    if (segoeSym.existsSync()) {
      robotoLoader.addFont(
        Future.value(ByteData.view(segoeSym.readAsBytesSync().buffer)),
      );
    }
    await robotoLoader.load();
  }

  if (segoeSym.existsSync()) {
    final symLoader = FontLoader('Segoe UI Symbol');
    symLoader.addFont(
      Future.value(ByteData.view(segoeSym.readAsBytesSync().buffer)),
    );
    await symLoader.load();
  }
}

Future<void> captureWidgetScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String fileName, {
  double pixelRatio = 1.0,
}) async {
  final boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    throw StateError('RenderRepaintBoundary not found for key: $boundaryKey');
  }

  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode image to PNG for $fileName');
    }

    final outDir = Directory('reference/stage_i_evidence');
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }

    final file = File('reference/stage_i_evidence/$fileName');
    file.writeAsBytesSync(byteData.buffer.asUint8List());
  });
}

Widget wrapWithStageIApp({
  required Widget child,
  required GlobalKey boundaryKey,
  ThemeData? theme,
  Map<String, WidgetBuilder>? routes,
}) {
  final baseTheme = theme ?? AppTheme.lightTheme;
  return MaterialApp(
    theme: baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamilyFallback: const ['Segoe UI Symbol', 'Roboto'],
      ),
    ),
    routes: routes ?? const {},
    debugShowCheckedModeBanner: false,
    home: RepaintBoundary(key: boundaryKey, child: child),
  );
}

Future<void> renderAndCapture(
  WidgetTester tester,
  Widget screen,
  String fileName, {
  Duration pumpDelay = const Duration(milliseconds: 350),
  Duration settleDelay = const Duration(milliseconds: 550),
  Map<String, WidgetBuilder>? routes,
}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final key = GlobalKey();
  await tester.pumpWidget(
    wrapWithStageIApp(child: screen, boundaryKey: key, routes: routes),
  );
  await tester.pump();
  if (pumpDelay > Duration.zero) {
    await tester.pump(pumpDelay);
  }
  if (settleDelay > Duration.zero) {
    await tester.pump(settleDelay);
  }

  await captureWidgetScreenshot(tester, key, fileName, pixelRatio: 1.0);

  // Unmount cleanly to cancel any ongoing animation tickers or timers
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}
