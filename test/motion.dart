import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import "package:spiderclicker/main.dart";
import "package:spiderclicker/visual.dart";
import 'package:spiderclicker/game.dart';

/// Render an actual widget sequence on the test clock, without device chrome.
void main() {
  testWidgets('Abertura e partida', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(393, 852);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final vault = Vault(await SharedPreferences.getInstance());
    final g = Game();
    final font = FontLoader('Nunito')
      ..addFont(rootBundle.load('assets/font/Nunito.ttf'));
    await t.runAsync(font.load);
    final key = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: App(vault, initial: g),
      ),
    );
    final dir = Directory(Platform.environment['FRAMES'] ?? 'build/frames')
      ..createSync(recursive: true);
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    for (int i = 0; i < 300; i++) {
      if (i == 90) await t.tap(find.text('Jogar'));
      if (i >= 116 && i < 212 && i % 3 == 2) {
        await t.tap(find.byKey(const Key('spider')));
      }
      if (i == 220) {
        await t.tap(
          find
              .byWidgetPredicate(
                (w) => w is Press && w.label == 'Capturar inseto',
              )
              .last,
        );
      }
      if (i == 245) await t.tap(find.text('Melhorias').last);
      if (i == 269) await t.tap(find.text('Patas Fortalecidas'));
      if (i == 289) await t.tap(find.text('Comprar ×1  ·  10'));
      await t.pump(const Duration(microseconds: 33333));
      await t.runAsync(() async {
        final pic = await boundary.toImage(pixelRatio: 2);
        final bytes = await pic.toByteData(format: ui.ImageByteFormat.png);
        File(
          '${dir.path}/$i.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
        pic.dispose();
      });
    }
    await t.pumpWidget(const SizedBox.shrink());
  });
}
