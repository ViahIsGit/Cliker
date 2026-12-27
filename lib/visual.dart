import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/physics.dart';

const unit = 4.0;
const ink = Color(0xff191919),
    paper = Color(0xfff7f7f7),
    black = Color(0xff242424);
ThemeData design(bool dark) {
  final fg = dark ? Colors.white : ink,
      bg = dark ? const Color(0xff111111) : paper,
      surface = dark ? const Color(0xff1c1c1c) : Colors.white;
  final palette =
      ColorScheme.fromSeed(
        seedColor: ink,
        brightness: dark ? Brightness.dark : Brightness.light,
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ).copyWith(
        primary: dark ? const Color(0xfff5f5f5) : black,
        onPrimary: dark ? ink : Colors.white,
        surface: surface,
        onSurface: fg,
        onSurfaceVariant: dark
            ? const Color(0xffaaaaaa)
            : const Color(0xff696969),
        surfaceContainer: dark
            ? const Color(0xff282828)
            : const Color(0xffeeeeee),
        outlineVariant: dark
            ? const Color(0xff383838)
            : const Color(0xffdedede),
        error: fg,
        surfaceTint: Colors.transparent,
      );
  return ThemeData(
    colorScheme: palette,
    scaffoldBackgroundColor: bg,
    fontFamily: 'Nunito',
    dividerColor: palette.outlineVariant,
    splashFactory: NoSplash.splashFactory,
    disabledColor: const Color(0xffbdbdbd),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: fg,
      centerTitle: true,
      elevation: 0,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: fg,
      inactiveTrackColor: palette.outlineVariant,
    ),
  );
}

TextStyle type(double size, {Color? color, int w = 700, double space = 0}) =>
    TextStyle(
      fontSize: size,
      color: color,
      fontWeight: FontWeight.values[w ~/ 100 - 1],
      fontVariations: [FontVariation('wght', w.toDouble())],
      letterSpacing: space,
      height: 1.22,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
Widget svg(String id, double size, [Color? tint]) => SvgPicture.asset(
  'assets/${id.contains('/') ? id : 'ui/$id'}.svg',
  width: size,
  height: id == 'logo' ? size * .18 : size,
  colorFilter: tint == null ? null : ColorFilter.mode(tint, BlendMode.srcIn),
);
Widget fit(Widget w) => FittedBox(fit: BoxFit.scaleDown, child: w);

class Press extends StatefulWidget {
  final String label;
  final VoidCallback? action;
  final Widget child;
  final bool selected;
  const Press(
    this.label,
    this.action,
    this.child, {
    super.key,
    this.selected = false,
  });
  @override
  State<Press> createState() => _Press();
}

class _Press extends State<Press> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final cb = widget.action;
    return Semantics(
      label: widget.label,
      button: true,
      enabled: cb != null,
      selected: widget.selected,
      onTap: cb,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: cb,
        onTapDown: cb == null ? null : (_) => setState(() => down = true),
        onTapCancel: () => setState(() => down = false),
        onTapUp: (_) => setState(() => down = false),
        child: AnimatedScale(
          scale: down ? 0.965 : 1,
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 110,
          ),
          curve: Curves.easeOut,
          child: Opacity(
            opacity: cb == null
                ? 0.42
                : down
                ? 0.68
                : 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class Spider extends StatefulWidget {
  final List<int> look;
  final int stage, combo, jump, transform;
  final bool asleep, rage, pressed;
  final double intensity, size;
  const Spider({
    super.key,
    required this.size,
    this.look = const [],
    this.stage = 0,
    this.combo = 0,
    this.jump = 0,
    this.transform = 0,
    this.intensity = 0,
    this.asleep = false,
    this.pressed = false,
    this.rage = false,
  });
  @override
  State<Spider> createState() => _Spider();
}

class _Spider extends State<Spider> with TickerProviderStateMixin {
  late final cycle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  late final spring = AnimationController.unbounded(vsync: this);
  late final evolve = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
    value: 1,
  );
  @override
  void initState() {
    super.initState();
    if (widget.intensity > 0) cycle.repeat();
  }

  @override
  void didUpdateWidget(Spider old) {
    super.didUpdateWidget(old);
    if (widget.intensity == 0) {
      cycle.stop();
      return;
    }
    if (!cycle.isAnimating) cycle.repeat();
    if (widget.jump != old.jump) {
      spring.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 680, damping: 22),
          -1,
          0,
          old.combo == widget.combo ? 26 : 0,
        ),
      );
    }
    if (widget.transform != old.transform) evolve.forward(from: 0);
  }

  @override
  void dispose() {
    cycle.dispose();
    spring.dispose();
    evolve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final legs = List.generate(8, (i) => svg('spider/leg$i', s));
    final body = svg('spider/body', s), eyes = svg('spider/eyes', s);
    final top = [
      for (int i in [5, 2, 1, 0])
        if (widget.look.length > i && widget.look[i] >= 0)
          svg('wear/${widget.look[i]}', s),
    ];
    final rear = [
      for (int i in [4, 3])
        if (widget.look.length > i && widget.look[i] >= 0)
          svg('wear/${widget.look[i]}', s),
    ];
    final pattern = widget.stage == 0
        ? null
        : svg('spider/stage${widget.stage}', s);
    return SizedBox.square(
      dimension: s,
      child: AnimatedBuilder(
        animation: Listenable.merge([cycle, spring, evolve]),
        builder: (_, child) {
          final t = cycle.value * 12 * pi * 2,
              k = widget.intensity,
              p = (spring.value - (widget.pressed ? 0.35 : 0)) * k;
          final breath = sin(t * (widget.asleep ? 0.25 : .5)) * k;
          final speed = widget.rage
              ? 4
              : widget.combo >= 25
              ? 2
              : 1;
          final blink = widget.asleep
              ? 0.1
              : 1 -
                    k *
                        max(0, 1 - ((cycle.value * 3 % 1) - .85).abs() * 54) *
                        .96;
          return Transform.translate(
            offset: Offset(0, (-s * .009 * breath - s * .07 * max(p, 0))),
            child: Transform.scale(
              scaleX: 1 - p * .065,
              scaleY: 1 + p * .135,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ...rear,
                  for (int i = 0; i < 8; i++)
                    Transform.rotate(
                      alignment: const Alignment(0, .13),
                      angle:
                          k * (.028 + .004 * speed) * sin(t * speed + i * 1.3) +
                          p * .13 * (i < 4 ? 1 : -1),
                      child: legs[i],
                    ),
                  Transform.scale(
                    scaleY: 1 + breath * .028,
                    alignment: const Alignment(0, .24),
                    child: body,
                  ),
                  ?pattern,
                  Transform.scale(
                    alignment: const Alignment(0, .18),
                    scaleY: blink,
                    child: eyes,
                  ),
                  ...top,
                  if (evolve.value < 1)
                    Opacity(
                      opacity: sin(pi * evolve.value),
                      child: Center(child: svg('cocoon', s, Colors.grey)),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class Threads extends CustomPainter {
  final Color fg;
  final bool home, rage;
  final int sector, stage;
  final double beat, wind;
  Threads(
    this.fg, {
    this.home = false,
    this.rage = false,
    this.sector = 0,
    this.stage = 0,
    this.beat = 0,
    this.wind = 0,
  });
  @override
  void paint(Canvas c, Size size) {
    double w = size.width, h = size.height;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void line(double a, double width) {
      p.color = fg.withValues(alpha: a);
      p.strokeWidth = width;
    }

    Offset radial(double t, double r) => Offset.fromDirection(t, r);
    void dot(Offset o, double r, double opacity) {
      c.drawCircle(o, r, Paint()..color = fg.withValues(alpha: opacity));
    }

    if (home) {
      for (int side = 0; side < 2; side++) {
        c.save();
        if (side == 1) {
          c.translate(w, h * .12);
          c.scale(-1, 1);
        }
        c.translate(-18, h * .18);
        final length = min(w * .39, h * .42) * (side == 1 ? 0.79 : 1);
        for (int i = 0; i < 7; i++) {
          final a = (i - 3) * .39;
          line(.19, .82);
          c.drawLine(
            Offset.zero,
            radial(a, length * (i.isEven ? 1.1 : 1.34)),
            p,
          );
          if (i < 6) {
            for (int j = 1; j <= 5; j++) {
              final r = length * j / 5;
              final end = radial(a + .39, r);
              line(.13 + j * .012, .76);
              c.drawPath(
                Path()
                  ..moveTo(radial(a, r).dx, radial(a, r).dy)
                  ..quadraticBezierTo(
                    radial(a + .195, r * .84).dx,
                    radial(a + .195, r * .84).dy,
                    end.dx,
                    end.dy,
                  ),
                p,
              );
              if ((i * 7 + j * 11 + side) % 8 == 1) dot(end, 2.25, .32);
            }
          }
        }
        c.restore();
      }
      line(.54, 1.2);
      c.drawLine(Offset(w / 2, -h * .14), Offset(w / 2 + wind, h * .48), p);
      for (final d in [.07, .15, .17]) {
        dot(Offset(w / 2 + wind * d / .48, h * d), d == .07 ? 2.6 : 1.35, .55);
      }
      for (int i = 0; i < 2; i++) {
        final path = i == 0
            ? (Path()
                ..moveTo(-3, h * .77)
                ..cubicTo(w * .32, h * .8, w * .02, h * .49, w * .21, h * .44))
            : (Path()
                ..moveTo(w, h * .46)
                ..cubicTo(w * .78, h * .54, w, h * .73, w * .8, h * .77));
        line(.42, 1.12);
        for (final m in path.computeMetrics()) {
          for (double j = 0; j < m.length; j += 7) {
            c.drawPath(m.extractPath(j, j + 2.3), p);
          }
        }
      }
      for (final v in [
        [.25, .29, 5.0],
        [.75, .41, 7.0],
        [.24, .75, 6.0],
        [.68, .83, 4.0],
        [.13, .51, 3.0],
        [.88, .36, 3.0],
        [.33, .84, 2.0],
        [.78, .26, 2.0],
      ]) {
        final q = Offset(w * v[0], h * v[1]);
        double r = v[2];
        line(.55, 1.4);
        c.drawLine(q - Offset(r, 0), q + Offset(r, 0), p);
        c.drawLine(q - Offset(0, r), q + Offset(0, r), p);
      }
      return;
    }
    c.clipRect(Offset.zero & size);
    c.translate(w / 2, h / 2);
    final radius = min(w * .49, h * .5) * (rage ? 1.14 : 1);
    final rings = 5 + stage;
    for (int i = 0; i < 8; i++) {
      double a = i * pi / 4 - pi / 2;
      final lit = i < sector;
      line(lit ? 0.68 : .24, lit ? 1.9 : 1);
      c.drawLine(Offset.zero, radial(a, radius * 1.6), p);
      for (int j = 1; j <= rings; j++) {
        final r = radius * j / rings;
        final start = radial(a, r),
            end = radial(a + pi / 4, r),
            ctrl = radial(a + pi / 8, r * (.68 + .07 * beat * sin(i + j)));
        line(
          rage
              ? 0.6
              : lit
              ? 0.46
              : .19,
          rage
              ? 2
              : lit
              ? 1.35
              : .85,
        );
        c.drawPath(
          Path()
            ..moveTo(start.dx, start.dy)
            ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy),
          p,
        );
        if (j == rings || j % 3 == 0) {
          dot(start, lit ? 3.2 : 2, lit ? 0.9 : .35);
        }
      }
    }
  }

  @override
  bool shouldRepaint(Threads old) =>
      fg != old.fg ||
      home != old.home ||
      sector != old.sector ||
      beat != old.beat ||
      wind != old.wind ||
      stage != old.stage ||
      rage != old.rage;
}
