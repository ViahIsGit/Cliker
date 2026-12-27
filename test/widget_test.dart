import 'dart:io';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiderclicker/main.dart';
import 'package:spiderclicker/game.dart';

void main() {
  for (final size in [
    const Size(393, 852),
    const Size(320, 568),
    const Size(412, 915),
  ]) {
    testWidgets('Partida, multitoque e navegação $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final vault = Vault(await SharedPreferences.getInstance());
      final g = Game();
      g.opt['intro'] = 0;
      g.opt['theme'] = size.width == 412 ? 1 : 0;
      final loader = FontLoader('Nunito')
        ..addFont(rootBundle.load('assets/font/Nunito.ttf'));
      await t.runAsync(loader.load);
      final key = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: App(vault, initial: g),
        ),
      );
      Future<void> snap(String name) async {
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
        await t.pump();
        if (Platform.environment['SHOTS'] == null) return;
        await t.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final pic = await boundary.toImage(pixelRatio: 1);
          final bytes = await pic.toByteData(format: ui.ImageByteFormat.png);
          File(
            '../scratch/$name${size.width.toInt()}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      Future<void> tap(String s) async {
        await t.tap(find.text(s).last);
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      }

      await snap('home');
      await tap('Jogar');
      await snap('play');
      final p = t.getCenter(find.byKey(const Key('spider')));
      final a = await t.startGesture(p, pointer: 1);
      final b = await t.startGesture(p + const Offset(28, 0), pointer: 2);
      await a.up();
      await b.up();
      await t.pump();
      expect(g.taps, 2);
      for (int i = 0; i < 12; i++) {
        await t.tapAt(p);
        await t.pump(const Duration(milliseconds: 60));
      }
      await snap('hit');
      await tap('Melhorias');
      await snap('shop');
      await tap('Patas Fortalecidas');
      await snap('quick');
      await tap('Comprar ×1  ·  10');
      expect(g.level[0], 1);
      await tap('Coleção');
      await snap('collection');
      await tap('Estilo');
      await snap('wear');
      await tap('Ambientes');
      await snap('scenes');
      await tap('Missões');
      await snap('missions');
      await tap('Conquistas');
      await snap('medals');
      await tap('Perfil');
      await snap('profile');
      await tap('Renascimento');
      await snap('tree');
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
