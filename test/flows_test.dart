import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiderclicker/main.dart';
import 'package:spiderclicker/visual.dart';
import 'package:spiderclicker/game.dart';
import 'package:spiderclicker/mini.dart';
import 'package:spiderclicker/catalog.dart';

void main() {
  testWidgets('Área segura, abertura, áudio, tema, evolução e traje', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(393, 852);
    t.view.padding = const FakeViewPadding(top: 59, bottom: 34);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPadding);
    SharedPreferences.setMockInitialValues({});
    final vault = Vault(await SharedPreferences.getInstance());
    final g = Game();
    g['gems'] = 20;
    g['shards'] = 3;
    await t.pumpWidget(App(vault, initial: g));
    for (int i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    Future<void> press(Finder f) async {
      if (f.hitTestable().evaluate().isEmpty) await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds: 550));
      await t.pump();
    }

    Finder button(String s) =>
        find.byWidgetPredicate((w) => w is Press && w.label == s);
    await press(button('Áudio'));
    expect(g.opt['volume'], 0);
    await press(button('Configurações'));
    await press(find.text('Escuro'));
    expect(g.opt['theme'], 1);
    await press(find.text('Reduzir movimento'));
    expect(g.opt['reduce'], 1);
    await t.binding.handlePopRoute();
    await t.pump();
    await t.pump(const Duration(milliseconds: 550));
    await press(button('Coleção'));
    await press(find.textContaining('Evoluir'));
    expect(g.stage, 1);
    await press(find.text('Estilo'));
    await press(find.text('Cartola'));
    await press(find.textContaining('Comprar'));
    expect(g.look[0], 0);
    await press(find.text('Salvar conjunto'));
    expect(g.favorites.length, 1);
    await press(button('Missões'));
    await press(find.text('Recompensa diária'));
    expect(g['gift'], 1);
    await press(button('Perfil'));
    await press(find.text('Aracne'));
    await t.enterText(find.byType(TextFormField).first, 'Luna');
    await press(find.text('Salvar'));
    expect(g.name, 'Luna');
    await t.pumpWidget(const SizedBox.shrink());
  });
  for (int i = 0; i < 4; i++) {
    testWidgets(games[i], (t) async {
      final g = Game(random: Random(1));
      await t.pumpWidget(MaterialApp(home: Mini(i, g, (_) {}, (s) => s)));
      await t.tap(find.text('Jogar'));
      await t.pump();
      if (i == 0) {
        await t.tap(find.byType(Press));
      }
      if (i == 1) {
        for (final n in [1, 2, 3, 6, 5, 4, 7, 8, 9]) {
          await t.tap(
            find.byWidgetPredicate((w) => w is Press && w.label == '$n'),
          );
          await t.pump();
        }
      }
      if (i == 2) {
        await t.tap(find.byType(Press).last);
      }
      if (i == 3) {
        for (int j = 0; j < 5 && g['games'] == 0; j++) {
          await t.pump(const Duration(seconds: 5));
          for (int k = 0; k <= j; k++) {
            if (g['games'] == 0) {
              await t.tap(find.byType(Press).first);
              await t.pump();
            }
          }
        }
      } else {
        await t.pump(const Duration(seconds: 31));
      }
      expect(g.scores[i], isNotEmpty);
      if (i == 1) expect(g.scores[i].first, 9);
      expect(g['games'], 1);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
