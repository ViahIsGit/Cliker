import 'dart:convert';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spiderclicker/game.dart';

void main() {
  test('combo, 4 ciclos, mariposa e frenesi', () {
    final g = Game(time: 1000, random: Random(42));
    for (int i = 1; i <= 500; i++) {
      g.touch(1000 + i * 50);
      if (i == 32) {
        expect(g.silver, isTrue);
        g.capture();
        expect(g['moth'], 1);
      }
      if (i == 64) {
        g.rage();
        expect(g.raging, isTrue);
        expect(g.frenzy - g.last, 15000);
      }
      if ([10, 25, 50, 100, 250, 500].contains(i)) {
        expect(
          g.multi10,
          {10: 15, 25: 20, 50: 30, 100: 50, 250: 80, 500: 100}[i],
        );
      }
    }
    expect(g.raging, isFalse);
    g.tick(27500);
    expect(g.combo, 500);
    g.tick(28000);
    expect(g.combo, 495);
  });
  test('loja e saldo exato para cada item', () {
    for (int i = 0; i < 50; i++) {
      final g = Game();
      g['xp'] = 10000;
      final (n, sum) = g.quote(i, 100);
      g.silk = sum;
      expect(g.buy(i, 1000), isTrue);
      expect(g.level[i], n);
      expect(g.silk, zero);
      expect(g.spent, sum);
      expect(g.buy(i, 1), isFalse);
    }
  });
  test('limite, ciclos de suspensão e frações', () {
    final g = Game(time: 0);
    g.level[8] = 1;
    g.tick(dayMs, offline: true);
    expect(g.away, b(28800));
    final h = Game.decode(g.encode());
    h.tick(dayMs, offline: true);
    expect(h.silk, g.silk);
    for (int i = 1; i <= 10; i++) {
      h.tick(dayMs + i * 100, offline: true);
    }
    expect(h.silk, b(28801));
    h.tree[5] = 2;
    h.tick(dayMs * 2, offline: true);
    expect(h.away, b(43200));
  });
  test('renascimento conserva progresso e impede duplicação', () {
    final g = Game();
    g.earn(b(10000000));
    g.touch(now());
    g.owned.add(9);
    g.buy(0, 1);
    final m = g.medalCount;
    g.rebirth();
    g.rebirth();
    expect(g['rebirth'], 1);
    expect(g.medalCount, greaterThanOrEqualTo(m));
    expect(g.silk, zero);
    expect(g.owned.contains(9), isTrue);
    expect(g.level[0], 0);
    expect(g.taps, 1);
    g.branch(1);
    expect(g.tree[1], 1);
  });
  test('migração, cópia reserva e rejeição de dados inválidos', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance(), v = Vault(p), g = Game();
    g.earn(b(10).pow(90));
    await v.save(g);
    await v.save(g);
    await p.setString('live', '{');
    expect(v.read().silk, g.silk);
    final old = jsonDecode(g.encode());
    old['v'] = 1;
    old['balance'] = old.remove('silk');
    expect(Game.decode(jsonEncode(old)).silk, g.silk);
    old['level'] = [];
    expect(() => Game.decode(jsonEncode(old)), throwsFormatException);
    await v.save(Game(), reset: true);
    expect(p.getString('reserve'), isNull);
  });
  test('resgate único por dia UTC', () {
    final g = Game(time: 0);
    g.claim('gift');
    final first = g.silk;
    g.claim('gift');
    expect(g.silk, first);
    g.tick(dayMs);
    g.claim('gift');
    expect(g.silk, first * b(2));
  });
}
