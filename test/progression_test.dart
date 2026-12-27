import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiderclicker/main.dart';
import 'package:spiderclicker/visual.dart';
import 'package:spiderclicker/game.dart';

void main() {
  test('economia de uma hora', () {
    final g = Game(time: 1000000, random: Random(8));
    for (int i = 0; i < 18000; i++) {
      g.touch(g.last + 200);
      if (g.visible) g.capture();
      if (g.charge == 64) g.rage();
      g.evolve();
      if (i % 20 == 0) {
        final n = g.next;
        if (n >= 0) g.buy(n, 1);
      }
      if (i == 299) expect(g.stage, inInclusiveRange(1, 3));
    }
    expect(g.stage, inInclusiveRange(5, 7));
    expect(g.essence, greaterThan(0));
  });
  test('ganhos e eventos persistentes', () {
    for (int i = 0; i < 5; i++) {
      final g = Game(time: 1000000);
      g.event = i;
      g.eventEnd = g.last + 20000;
      g.level[8] = 2;
      g.tick(g.last + 5000);
      expect(g.silk, b(i == 1 ? 50 : 10));
      final h = Game.decode(g.encode());
      expect(h.active, true);
      expect(h.event, i);
      h.tick(h.last + 20000, offline: true);
      expect(h.silk, b(i == 1 ? 210 : 50));
      expect(h.active, false);
    }
  });
  testWidgets('configurações, idioma e exclusão', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(393, 852);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final vault = Vault(await SharedPreferences.getInstance());
    final g = Game();
    g.opt['intro'] = 0;
    g['taps'] = 55;
    await t.pumpWidget(App(vault, initial: g));
    Future<void> press(Finder f) async {
      if (f.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          f,
          260,
          scrollable: find.byType(Scrollable).last,
        );
      }
      if (f.hitTestable().evaluate().isEmpty) await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      await t.pump();
    }

    Finder label(String s) =>
        find.byWidgetPredicate((w) => w is Press && w.label == s);
    await press(label('Configurações'));
    await press(find.text('English'));
    expect(find.text('Settings'), findsOneWidget);
    await press(find.text('Português'));
    for (final name in [
      'Vibração',
      'Abertura animada',
      'Partículas',
      'Economia de bateria',
      'Cenários detalhados',
      'Abreviar números',
    ]) {
      await press(find.text(name));
    }
    await press(find.text('Restaurar configurações'));
    expect(g.opt, defaults);
    await press(find.text('Apagar progresso'));
    await press(find.text('Cancelar'));
    expect(g.taps, 55);
    await press(find.text('Apagar progresso'));
    await press(find.text('Confirmar'));
    await vault.pending;
    expect(find.text('Jogar'), findsOneWidget);
    expect(vault.read().taps, 0);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('árvore, loja e prestígio', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(393, 852);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final vault = Vault(await SharedPreferences.getInstance());
    final g = Game();
    g.opt['intro'] = 0;
    g['xp'] = 10000;
    g.earn(b(1000000000));
    await t.pumpWidget(App(vault, initial: g));
    Future<void> press(String name) async {
      final f = name == '×10'
          ? find.text(name)
          : find.textContaining(name).last;
      if (f.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          f,
          260,
          scrollable: find.byType(Scrollable).last,
        );
      }
      if (f.hitTestable().evaluate().isEmpty) await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      await t.pump();
    }

    await press('Jogar');
    await press('Melhorias');
    await press('Automação');
    await press('×10');
    await press('Pequena Aranha');
    await press('Comprar');
    expect(g.level[8], 10);
    await press('Habilidades');
    await press('Magnetismo');
    await press('Comprar');
    expect(g.level[18], 10);
    await press('Perfil');
    await press('Renascimento');
    await press('Renascer');
    await press('Confirmar');
    expect(g['rebirth'], 1);
    await press('Renascimento');
    await press('Poder');
    await press('Melhorar');
    expect(g.tree[0], 1);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
