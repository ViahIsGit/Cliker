import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'catalog.dart';
import 'game.dart';
import 'visual.dart';

class Mini extends StatefulWidget {
  final int id;
  final Game game;
  final void Function(int) sound;
  final String Function(String) tr;
  const Mini(this.id, this.game, this.sound, this.tr, {super.key});
  @override
  State<Mini> createState() => _Mini();
}

class _Mini extends State<Mini> {
  final rng = Random();
  final sequence = <int>[], route = <int>[];
  Timer? timer;
  int score = 0, frame = 0, show = -1, index = 0, lives = 3, lane = 1;
  bool started = false, done = false, watch = false;
  double x = 0, y = 0;
  final drops = <({int start, int lane})>[];
  int get id => widget.id;
  String tr(String s) => widget.tr(s);
  Game get g => widget.game;
  void roll() {
    x = rng.nextDouble() * 1.6 - .8;
    y = rng.nextDouble() * 1.6 - .8;
  }

  void play() {
    started = true;
    done = false;
    score = frame = index = 0;
    lives = 3;
    sequence.clear();
    route.clear();
    drops.clear();
    roll();
    if (id == 3) extend();
    if (id != 3) {
      timer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
        while (frame < timer.tick && !done) {
          frame++;
          if (id == 2) {
            if (frame % 15 == 1) {
              drops.add((lane: rng.nextInt(3), start: frame));
            }
            for (final d in drops) {
              if (frame - d.start == 46) {
                if (d.lane == lane) {
                  lives--;
                } else {
                  score++;
                }
              }
            }
            drops.removeWhere((d) => frame - d.start > 54);
          }
          if (frame >= 750 || lives == 0) finish();
        }
        if (mounted) setState(() {});
      });
    }
    setState(() {});
  }

  void extend() {
    sequence.add(rng.nextInt(4));
    index = 0;
    watch = true;
    var step = -1;
    timer = Timer.periodic(const Duration(milliseconds: 370), (t) {
      step++;
      if (step >= sequence.length * 2) {
        watch = false;
        t.cancel();
        show = -1;
      } else {
        show = step.isEven ? sequence[step ~/ 2] : -1;
        if (show >= 0) widget.sound(1);
      }
      setState(() {});
    });
  }

  void finish() {
    if (done) return;
    timer?.cancel();
    done = true;
    g.finish(id, score);
    widget.sound(2);
  }

  void choose(int i) {
    if (watch || done) return;
    if (id == 1) {
      if (route.contains(i)) return;
      if (route.isNotEmpty) {
        int a = route.last;
        bool adjacent = (a ~/ 3 - i ~/ 3).abs() + (a % 3 - i % 3).abs() == 1;
        if (!adjacent || blocked(a, i)) return;
      }
      route.add(i);
      if (route.length == 9) {
        score += 9;
        route.clear();
      }
    } else {
      if (sequence[index++] != i) {
        finish();
      } else if (index == sequence.length) {
        score += index;
        extend();
      }
    }
    setState(() {});
  }

  bool blocked(int a, int b) =>
      walls.any((w) => w.contains(a) && w.contains(b));
  List<List<int>> get walls => score % 2 == 0
      ? [
          [0, 3],
          [4, 7],
        ]
      : [
          [1, 2],
          [3, 4],
        ];
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr(games[id]))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                tr(
                  [
                    'Toque nos insetos antes que o tempo acabe.',
                    'Passe pelos nove pontos uma vez. Ligue vizinhos sem atravessar as barras.',
                    'Toque em uma das três faixas para fugir da chuva.',
                    'Observe os sinais e repita a sequência.',
                  ][id],
                ),
                textAlign: TextAlign.center,
                style: type(17),
              ),
              if (!started || done) ...[
                const Spacer(),
                svg(['bug/4', 'web', 'gem', 'mark'][id], 120, color.onSurface),
                const SizedBox(height: 24),
                Text(
                  done
                      ? '${tr("Pontos")}  $score  ·  +$score XP'
                      : id == 3
                      ? tr('Sem limite de tempo')
                      : '30 s',
                  style: type(20),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: play,
                  child: Text(tr(done ? 'Jogar de novo' : 'Jogar')),
                ),
              ] else ...[
                const SizedBox(height: 18),
                Text(
                  '${tr("Pontos")}  $score    ${id == 3 ? tr(watch ? "Observe" : "Sua vez") : "${30 - frame ~/ 25}s"}  ${id == 2 ? "♥ $lives" : ""}',
                  style: type(22),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final w = box.maxWidth, h = box.maxHeight;
                      Offset pt(int n) =>
                          Offset((n % 3 + .5) * w / 3, (n ~/ 3 + .5) * h / 3);
                      return Stack(
                        children: [
                          if (id == 0)
                            Align(
                              alignment: Alignment(x, y),
                              child: Press(tr('Capturar inseto'), () {
                                score++;
                                roll();
                                widget.sound(0);
                                setState(() {});
                              }, svg('bug/${score % 5}', 66)),
                            ),
                          if (id == 1) ...[
                            for (final pair in [
                              ...walls,
                              for (int i = 1; i < route.length; i++)
                                [route[i - 1], route[i]],
                            ])
                              segment(
                                pt(pair.first),
                                pt(pair.last),
                                walls.contains(pair),
                                color.onSurface,
                              ),
                            for (int i = 0; i < 9; i++)
                              Positioned(
                                left: pt(i).dx - 23,
                                top: pt(i).dy - 23,
                                child: Press(
                                  '${i + 1}',
                                  () => choose(i),
                                  CircleAvatar(
                                    radius: 23,
                                    backgroundColor: route.contains(i)
                                        ? color.primary
                                        : color.outlineVariant,
                                    child: Text(
                                      route.contains(i)
                                          ? '${route.indexOf(i) + 1}'
                                          : '',
                                      style: type(18, color: color.onPrimary),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                          if (id == 2) ...[
                            for (int i = 0; i < 3; i++)
                              Positioned(
                                left: i * w / 3,
                                top: 0,
                                width: w / 3,
                                height: h,
                                child: Press(
                                  '${i + 1}',
                                  () => setState(() => lane = i),
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        left: BorderSide(
                                          color: color.outlineVariant,
                                        ),
                                      ),
                                      color: i == lane
                                          ? color.surfaceContainer
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            for (final d in drops)
                              Positioned(
                                left: (d.lane + .5) * w / 3 - 13,
                                top: (frame - d.start) * (h - 48) / 46 - 13,
                                child: IgnorePointer(
                                  child: svg('gem', 26, color.onSurface),
                                ),
                              ),
                            Positioned(
                              left: (lane + .5) * w / 3 - 36,
                              bottom: 12,
                              child: IgnorePointer(
                                child: Spider(size: 72, look: g.look),
                              ),
                            ),
                          ],
                          if (id == 3)
                            Center(
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  for (int i = 0; i < 4; i++)
                                    Press(
                                      '${i + 1}',
                                      watch ? null : () => choose(i),
                                      Container(
                                        width: w * .43,
                                        height: min(h * .4, w * .43),
                                        alignment: Alignment.center,
                                        color: show == i
                                            ? color.primary
                                            : color.outlineVariant,
                                        child: Text(
                                          '${i + 1}',
                                          style: type(
                                            30,
                                            color: show == i
                                                ? color.onPrimary
                                                : color.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                if (id == 1)
                  TextButton(
                    onPressed: () => setState(route.clear),
                    child: Text(tr('Desfazer fios')),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget segment(Offset a, Offset b, bool wall, Color color) {
    final mid = (a + b) / 2, l = wall ? 40.0 : (b - a).distance;
    return Positioned(
      left: mid.dx - l / 2,
      top: mid.dy - 2,
      child: Transform.rotate(
        angle: (a - b).direction + (wall ? pi / 2 : 0),
        child: Container(width: l, height: wall ? 7 : 2, color: color),
      ),
    );
  }
}
