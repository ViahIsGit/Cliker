import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spiderclicker/main.dart';
import 'package:spiderclicker/catalog.dart';
import 'package:spiderclicker/game.dart';

void main() {
  test('Catálogo, traduções e grupos de ilustrações', () {
    for (final entry in {
      'upgrade': upgrades,
      'wear': wear,
      'scene': environments,
    }.entries) {
      for (int i = 0; i < entry.value.length; i++) {
        final s = entry.value[i];
        expect(english(s), isNotEmpty);
        expect(File('assets/${entry.key}/$i.svg').existsSync(), isTrue);
      }
    }
    expect(wear.length, rarity.length);
    expect(upgrades.length, 50);
    expect(wear.length, 30);
    expect(environments.length, 10);
    expect(List.generate(80, medalName).toSet().length, 80);
  });
  test('Decodifica todos os SVGs sem imagens incorporadas', () async {
    for (final f
        in Directory('assets')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.svg'))) {
      final data = f.readAsStringSync();
      expect(data.contains('<image'), isFalse, reason: f.path);
      final asset = await vg.loadPicture(SvgStringLoader(data), null);
      expect(asset.size.isEmpty, isFalse, reason: f.path);
      asset.picture.dispose();
    }
  });
  test('Bônus fracionário sobrevive ao salvamento', () {
    final g = Game(time: 10);
    for (int i = 0; i < 10; i++) {
      g.touch(10 + i);
    }
    expect(g.silk, b(10));
    final h = Game.decode(g.encode());
    h.touch(20);
    expect(h.silk, b(12));
  });
  test('Uma coleta de orvalho por intervalo', () {
    final g = Game(time: 10000);
    g.dew();
    g.dew();
    expect(g['gems'], 1);
    g.tick(g.last + 90000);
    g.dew();
    expect(g['gems'], 2);
  });
}
