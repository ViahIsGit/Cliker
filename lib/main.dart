import "package:flutter_svg/flutter_svg.dart" show SvgPicture;
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' show NumberFormat, DateFormat;
import 'package:http/http.dart' as http;

import 'visual.dart';
import 'game.dart';
import 'catalog.dart';
import 'mini.dart';
part 'pages.dart';
part 'settings.dart';
part 'locale.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final vault = Vault(await SharedPreferences.getInstance());
  runApp(App(vault));
}

class App extends StatefulWidget {
  final Vault vault;
  final Game? initial;
  const App(this.vault, {super.key, this.initial});
  @override
  State<App> createState() => Shell();
}

class Shell extends State<App>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late Game g;
  late final intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1750),
  );
  late final wind = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  late final wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 430),
    value: 1,
  );
  late final nav = GlobalKey<NavigatorState>();

  final sounds = <AudioPlayer>[];
  int tab = -1,
      category = 0,
      count = 1,
      section = 0,
      mission = 0,
      soundIndex = 0,
      notice = 0;
  bool paused = false;
  bool pressed = false;
  Timer? timer;
  final bursts = <({int id, Offset pos, String value})>[];
  int? trial;
  int lastLanding = 0;
  BuildContext get ctx => nav.currentContext!;
  ColorScheme get colors => Theme.of(ctx).colorScheme;
  Color get fg => colors.onSurface;
  Color get sub => colors.onSurfaceVariant;
  bool get en => g.opt['lang'] == 1;
  String tr(String text) => en ? english(text) : text;
  String get locale => en ? 'en_US' : 'pt_BR';
  double get motion =>
      g.opt['reduce'] == 1 ||
          WidgetsBinding
              .instance
              .platformDispatcher
              .accessibilityFeatures
              .disableAnimations
      ? 0
      : g.opt['motion']! / 100;
  double get ambient => g.opt['battery'] == 1 ? 0 : motion;
  String get perTap {
    final rest = (g.rawTap % b(4000)).toInt();
    if (rest == 0 || g.tapValue > b(9999)) return fmt(g.tapValue);
    return NumberFormat('0.####', locale).format(g.rawTap.toInt() / 4000);
  }

  String fmt(Object n) {
    var s = n.toString();
    if (g.opt['short'] == 1 && s.length > 4) {
      int i = (s.length - 1) ~/ 3;
      var suffix = [
        '',
        en ? 'K' : ' mil',
        'M',
        'B',
        'T',
        'Qa',
        'Qi',
        'Sx',
        'Sp',
        'Oc',
        'No',
        'Dc',
      ];
      final d = s.length - i * 3;
      return '${s.substring(0, d)}${s[d] == '0' ? '' : '${en ? '.' : ','}${s[d]}'}${i < suffix.length ? suffix[i] : 'e${i * 3}'}';
    }
    return s.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]}${en ? ',' : '.'}',
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    g = widget.initial ?? widget.vault.read();
    g.tick(now(), offline: true);
    g.addListener(update);
    if (ambient > 0) wind.repeat();
    if (g.opt['intro'] == 1 && motion > 0) {
      intro.forward();
    } else {
      intro.value = 1;
    }
    intro.addListener(update);
    if (widget.initial == null) {
      for (int i = 0; i < 5; i++) {
        final a = AudioPlayer();
        sounds.add(a);
        a
            .setSource(AssetSource('sound/${i < 3 ? 0 : i - 2}.wav'))
            .catchError((_) {});
      }
    }
    startClock();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) welcome();
    });
  }

  void startClock() {
    timer?.cancel();
    int i = 0;
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if ((tab == 2 && g.opt['battery'] == 0) || i % 4 == 0) g.tick(now());
      if (++i % 12 == 0) widget.vault.save(g);
    });
  }

  void welcome() {
    widget.vault.save(g);
    if (g.away > zero) {
      final a = g.away;
      g.away = zero;
      sheet(
        'Enquanto você dormia',
        () => [
          svg('silk', 48, fg),
          txt('+ ${fmt(a)}', 34, w: 900),
          txt('Seda · até ${g.cap} h offline', 15, c: sub),
          button('Recolher', close),
        ],
      );
    }
  }

  void update() {
    if (!mounted) return;
    if (g.visible && lastLanding != g.insectEnd && motion > 0) {
      lastLanding = g.insectEnd;
      wave.forward(from: 0);
    }
    if (notice != g.noticeId) {
      notice = g.noticeId;
      if (g.notice.startsWith('★')) feedback(2);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) toast(g.notice);
      });
    }
    setState(() {});
  }

  void feedback([int n = 0]) {
    if (g.opt['haptic'] == 1 && widget.initial == null) {
      HapticFeedback.lightImpact();
    }
    if (sounds.isNotEmpty && g.opt['volume']! > 0) {
      final a = sounds[n == 0 ? soundIndex++ % 3 : n + 2];
      a
          .play(AssetSource('sound/$n.wav'), volume: g.opt['volume']! / 100)
          .catchError((_) {});
    }
  }

  OverlayEntry? banner;
  Timer? hideNotice;
  final homeCatch = [0, 0];
  void toast(String s) {
    hideNotice?.cancel();
    banner?.remove();
    final item = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.paddingOf(context).top + (tab == 2 ? 142 : 66),
        left: 24,
        right: 24,
        child: IgnorePointer(
          child: Center(
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 180),
              tween: Tween(begin: 0, end: 1),
              builder: (_, t, child) => Opacity(opacity: t, child: child),
              child: Material(
                color: fg,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 18,
                  ),
                  child: fit(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.startsWith('★')) ...[
                          svg('trophy', 20, colors.surface),
                          const SizedBox(width: 8),
                        ],
                        txt(s.replaceAll('★  ', ''), 15, c: colors.surface),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    banner = item;
    nav.currentState!.overlay!.insert(item);
    hideNotice = Timer(const Duration(milliseconds: 1050), () {
      if (mounted && banner == item) {
        item.remove();
        banner = null;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && paused) {
      paused = false;
      g.tick(now(), offline: true);
      welcome();
      startClock();
    } else if (state != AppLifecycleState.resumed && !paused) {
      paused = true;
      timer?.cancel();
      g.tick(now());
      widget.vault.save(g);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    hideNotice?.cancel();
    g.removeListener(update);
    for (final a in sounds) {
      a.dispose();
    }
    intro.dispose();
    wind.dispose();
    wave.dispose();
    super.dispose();
  }

  void go(int i) {
    setState(() {
      tab = i;
      trial = null;
      if (i == 2) {
        g.jump++;
        feedback(1);
      }
    });
  }

  void close() => nav.currentState!.pop();
  Widget txt(
    String s,
    double size, {
    Color? c,
    int w = 700,
    double space = 0,
    TextAlign? align,
  }) => Text(
    tr(s),
    textAlign: align,
    style: type(size, color: c ?? fg, w: w, space: space),
  );
  Widget icon(
    String id,
    String label,
    VoidCallback f, {
    double size = 23,
    bool circle = false,
  }) => Press(
    tr(label),
    f,
    Container(
      width: 46,
      height: 46,
      decoration: circle
          ? BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.outlineVariant),
            )
          : null,
      alignment: Alignment.center,
      child: svg(id, size, fg),
    ),
  );
  Widget button(
    String label,
    VoidCallback? cb, {
    String? symbol,
    bool primary = true,
    double height = 54,
  }) => Press(
    tr(label),
    cb,
    Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary ? colors.primary : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: fit(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (symbol != null) ...[
              svg(symbol, 21, primary ? colors.onPrimary : fg),
              const SizedBox(width: 10),
            ],
            txt(
              label,
              height >= 60 ? 21 : 16,
              c: primary ? colors.onPrimary : fg,
              w: 900,
            ),
          ],
        ),
      ),
    ),
  );
  Future<void> sheet(String title, List<Widget> Function() body) =>
      showModalBottomSheet<void>(
        context: ctx,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (context) => ListenableBuilder(
          listenable: g,
          builder: (_, child) => SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                0,
                24,
                24 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  txt(title, 23, w: 900, align: TextAlign.center),
                  ...body(),
                ],
              ),
            ),
          ),
        ),
      );
  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: nav,

    debugShowCheckedModeBanner: false,
    title: 'SpiderClicker',
    locale: Locale(en ? 'en' : 'pt'),
    supportedLocales: const [Locale('pt'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: light,
    darkTheme: dark,
    themeMode: [
      ThemeMode.light,
      ThemeMode.dark,
      ThemeMode.system,
    ][g.opt['theme']!],
    builder: (c, w) => MediaQuery(
      data: MediaQuery.of(c).copyWith(disableAnimations: motion == 0),
      child: w!,
    ),
    home: Builder(
      builder: (c) {
        Theme.of(c);
        return PopScope(
          canPop: tab < 0,
          onPopInvokedWithResult: (pop, _) {
            if (!pop) go(tab == 2 ? -1 : 2);
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: tab == -1 || tab == 2
                            ? arena()
                            : [
                                shop,
                                collection,
                                arena,
                                missions,
                                profile,
                              ][tab](),
                      ),
                      if (tab >= 0) navbar(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
  late final light = design(false), dark = design(true);
  Widget navbar() => Container(
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: colors.outlineVariant)),
    ),
    child: Row(
      children: [for (int i = 0; i < 5; i++) Expanded(child: navItem(i))],
    ),
  );
  Widget navItem(int i) {
    final name = ['Melhorias', 'Coleção', 'Jogar', 'Missões', 'Perfil'][i],
        selected = tab == i;
    final unread =
        i == 3 && g.news ||
        i == 0 && g.next >= 0 && g.silk >= g.price(g.next, g.level[g.next]);
    return Press(
      tr(name),
      () => go(i),
      Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 130),
            height: 2,
            width: selected ? 28 : 0,
            color: fg,
          ),
          SizedBox(
            height: 38,
            child: Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  svg(
                    ['up', 'collection', 'mark', 'trophy', 'profile'][i],
                    i == 2 ? 32 : 23,
                    selected ? fg : sub,
                  ),
                  if (unread)
                    Positioned(
                      right: -6,
                      top: -2,
                      child: CircleAvatar(radius: 3, backgroundColor: fg),
                    ),
                ],
              ),
            ),
          ),
          fit(txt(name, 11, c: selected ? fg : sub, w: selected ? 900 : 600)),
        ],
      ),
      selected: selected,
    );
  }

  Widget arena() => LayoutBuilder(
    builder: (c, box) {
      final home = tab < 0,
          w = box.maxWidth,
          h = box.maxHeight,
          compact = h < 680;
      final start = intro.value;
      final fade = ((start - .71) / .29).clamp(0.0, 1.0);
      final drop = Curves.easeOutBack.transform((start / .68).clamp(0.0, 1.0));
      final top = home
              ? h * .246
              : compact
              ? 148.0
              : 172.0,
          bottom = home
              ? h * .325
              : compact
              ? 105.0
              : 134.0;
      final field = max(1.0, h - top - bottom);
      final size = min(w * (home ? 0.59 : .57), field * .84);
      final center = top + field * .5;
      final j = g.next;
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          if (!home && g.opt['detail'] == 1)
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Color(0x99ffffff),
                    Color(0xccffffff),
                    Colors.transparent,
                  ],
                  stops: [0, .16, .38, .72, .87],
                ).createShader(rect),
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: wind,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(sin(wind.value * pi * 2) * 5, 0),
                      child: child,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      child: SvgPicture.asset(
                        'assets/scene/${g['scene']}.svg',
                        key: ValueKey(g['scene']),
                        fit: BoxFit.cover,
                        width: w,
                        height: h,
                        colorFilter: colors.brightness == Brightness.dark
                            ? const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (start < 1)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.white.withValues(alpha: 1 - fade),
              ),
            ),
          if (home)
            Positioned(
              top: h * .132,
              left: 0,
              right: 0,
              child: Center(
                child: ClipRect(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: ((start - .32) * 2.2).clamp(0.0, 1.0),
                    child: svg('logo', min(w * .825, h * .47), fg),
                  ),
                ),
              ),
            ),
          Positioned(
            top: top,
            left: 0,
            right: 0,
            height: field,
            child: Opacity(
              opacity: home ? fade : 1,
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: Listenable.merge([wind, wave]),
                  builder: (_, child) => CustomPaint(
                    painter: Threads(
                      fg,
                      home: home,
                      sector: g.taps % 8,
                      stage: g.stage,
                      rage: g.raging,
                      beat:
                          motion * (1 - wave.value) * sin(wave.value * pi * 5),
                      wind: home ? sin(wind.value * 2 * pi) * 6 : 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (start < 1)
            Positioned(
              left: w * .5,
              top: 0,
              width: 1,
              height: max(0, drop * center - size * .2),
              child: Opacity(
                opacity: 1 - fade,
                child: ColoredBox(color: sub),
              ),
            ),
          if (home)
            Positioned(
              top: center + size * .48,
              left: w * .33,
              right: w * .33,
              height: 14,
              child: ClipOval(
                child: Opacity(
                  opacity: fade,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          fg.withValues(alpha: .13),
                          fg.withValues(alpha: 0),
                        ],
                        radius: 5.2,
                        transform: const GradientRotation(0),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          AnimatedPositioned(
            key: const ValueKey('hero'),
            duration: Duration(
              milliseconds: start < 1 || motion == 0 ? 0 : 260,
            ),
            curve: Curves.easeOutCubic,
            top: center - size * .5 - (1 - drop) * (center + size * .65),
            left: (w - size) / 2,
            width: size,
            height: size,
            child: AnimatedBuilder(
              animation: wind,
              builder: (_, child) => Transform.translate(
                offset: Offset(
                  home ? sin(wind.value * pi * 2) * 6 * ambient : 0,
                  home ? sin(wind.value * 4 * pi) * 3 * ambient : 0,
                ),
                child: Transform.rotate(
                  angle: home ? sin(wind.value * pi * 2) * .048 : 0,
                  child: child,
                ),
              ),
              child: Semantics(
                button: true,
                label: tr('Produzir Seda'),
                onTap: () => hit(Offset(w / 2, center)),
                child: Listener(
                  key: const Key('spider'),
                  behavior: HitTestBehavior.opaque,
                  onPointerUp: (_) => setState(() => pressed = false),
                  onPointerCancel: (_) => setState(() => pressed = false),
                  onPointerDown: (e) {
                    pressed = true;
                    hit(
                      e.localPosition +
                          Offset((w - size) / 2, center - size / 2),
                    );
                  },
                  child: Spider(
                    pressed: pressed,
                    size: size,
                    stage: g.stage,
                    look: g.look,
                    intensity: motion,
                    combo: g.combo,
                    asleep: g.last - max(g.start, g.lastTap) > 45000,
                    rage: g.raging,
                    jump: g.jump,
                    transform: g.transform,
                  ),
                ),
              ),
            ),
          ),
          if (home)
            Positioned.fill(
              child: IgnorePointer(
                ignoring: fade < .8,
                child: Opacity(
                  opacity: fade,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 8,
                        left: 18,
                        right: 18,
                        child: Row(
                          children: [
                            Press(
                              tr('Perfil'),
                              () => go(4),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: colors.surfaceContainer,
                                    child: Spider(
                                      size: 34,
                                      look: g.look,
                                      stage: g.stage,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      txt('Nv. ${g.lv}', 14, w: 900),
                                      Row(
                                        children: [
                                          if (!widget.vault.failed)
                                            svg('check', 13, sub),
                                          txt(
                                            widget.vault.failed
                                                ? 'Erro ao salvar'
                                                : ' Salvo',
                                            11,
                                            c: sub,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            icon(
                              g.opt['volume'] == 0 ? 'mute' : 'volume',
                              'Áudio',
                              () => setOption(
                                'volume',
                                g.opt['volume'] == 0 ? 50 : 0,
                              ),
                              circle: true,
                            ),
                            const SizedBox(width: 10),
                            icon(
                              'gear',
                              'Configurações',
                              settings,
                              circle: true,
                            ),
                          ],
                        ),
                      ),
                      for (int i = 0; i < 2; i++)
                        if (g.last >= homeCatch[i])
                          Positioned(
                            left: w * (i == 0 ? 0.21 : .8) - 24,
                            top: top + field * (i == 0 ? 0.44 : .77) - 24,
                            child: fly(i == 0 ? 0 : 4, () {
                              homeCatch[i] = g.last + 12000;
                              g.spawn(i == 0 ? 0 : 4);
                              g.capture();
                              feedback(1);
                            }),
                          ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: bottom,
                        child: homeMenu(compact, w, h),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (!home) ...[
            Positioned(top: 0, left: 16, right: 16, child: hud(compact)),
            if (g.last >= g['dewAt'] && g.opt['detail'] == 1)
              Positioned(
                left: g['scene'].isEven ? w - 62 : 14,
                top: top + field * (.03 + .019 * (g['scene'] % 4)),
                child: icon('gem', 'Orvalho', () {
                  g.dew();
                  feedback(1);
                }, size: 21),
              ),
            if (g.visible)
              Positioned(
                top: top + field * g.y - 30,
                left: w * g.x - 30,
                child: fly(g.bug, () {
                  g.capture();
                  feedback(1);
                  wave.forward(from: 0);
                }, size: g.silver ? 58 : 40),
              ),
            if (g.active && g.event == 3)
              Positioned(
                left: w * .5 - 24,
                top: top + 6,
                child: icon('cocoon', 'Casulo misterioso', g.cocoon, size: 40),
              ),
            Positioned(
              bottom: 0,
              left: 16,
              right: 16,
              height: bottom,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: fit(
                          txt(
                            'Teia Viva   ${g.taps % 8}/8   ·   ${g.taps ~/ 8} ${g.taps ~/ 8 == 1 ? 'ciclo' : 'ciclos'}',
                            14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: button(
                          g.raging
                              ? 'Frenesi  ${(g.frenzy - g.last + 999) ~/ 1000}s'
                              : 'Frenesi  ${g.charge}/64',
                          g.charge == 64 && !g.raging ? g.rage : null,
                          symbol: 'bolt',
                          height: 44,
                        ),
                      ),
                    ],
                  ),
                  if (j >= 0)
                    Press(
                      tr(upgrades[j]),
                      () => detail(j),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        height: compact ? 48 : 60,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            svg('upgrade/$j', 34),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: fit(txt(upgrades[j], 15, w: 800)),
                              ),
                            ),
                            svg('silk', 17, fg),
                            const SizedBox(width: 5),
                            txt(fmt(g.price(j, g.level[j])), 14),
                            svg('next', 18, sub),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            for (final a in bursts)
              Positioned(
                key: ValueKey(a.id),
                left: a.pos.dx - 60,
                top: a.pos.dy - 58,
                width: 120,
                child: IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 630),
                    onEnd: () {
                      if (mounted) setState(() => bursts.remove(a));
                    },
                    builder: (_, v, child) => Opacity(
                      opacity: 1 - v * v,
                      child: Transform.translate(
                        offset: Offset(
                          ((a.id % 5) - 2) * 24 * v * motion,
                          -76 * v * motion,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            if (g.opt['particles'] == 1)
                              for (int i = 0; i < 5; i++)
                                Transform.translate(
                                  offset: Offset.fromDirection(
                                    i * 1.257,
                                    v * 78 * motion,
                                  ),
                                  child: svg('star', 8, fg),
                                ),
                            child!,
                          ],
                        ),
                      ),
                    ),
                    child: Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: fit(txt(a.value, 22, w: 900)),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      );
    },
  );
  void hit(Offset pos) {
    if (tab < 0) {
      g.jump++;
      g.lastTap = now();
      feedback();
      update();
      return;
    }
    g.jump++;
    final n = g.touch(now());
    feedback();
    wave.forward(from: 0);
    if (bursts.length >= 12) bursts.removeAt(0);
    bursts.add((id: g.taps, pos: pos, value: '+${fmt(n)}'));
  }

  Widget fly(int i, VoidCallback action, {double size = 32}) => Press(
    tr('Capturar inseto'),
    action,
    AnimatedBuilder(
      animation: wind,
      builder: (_, child) => Transform.translate(
        offset: Offset(
          5 * sin(wind.value * 4 * pi + i),
          6 * sin(wind.value * 6 * pi + i),
        ),
        child: child,
      ),
      child: Center(child: svg('bug/$i', size)),
    ),
  );
  Widget homeMenu(bool small, double w, double h) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      Press(
        tr('Recompensa diária'),
        () => go(3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            svg(g['gift'] == 0 ? 'gift' : 'games', 21, fg),
            const SizedBox(width: 8),
            txt(
              g['gift'] == 0 ? 'Recompensa diária' : 'Minijogos e eventos',
              14,
              w: 800,
            ),
            if (g.news) ...[
              const SizedBox(width: 7),
              CircleAvatar(backgroundColor: fg, radius: 3),
            ],
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: w * .092),
        child: button(
          g.taps == 0 ? 'Jogar' : 'Continuar',
          () => go(2),
          symbol: 'play',
          height: small ? 52 : 64,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i > 0)
                SizedBox(
                  height: 30,
                  child: VerticalDivider(
                    width: 1,
                    color: colors.outlineVariant,
                  ),
                ),
              Expanded(
                child: Press(
                  tr(['Coleção', 'Conquistas', 'Estatísticas', 'Estilo'][i]),
                  () {
                    section = i == 3 ? 1 : 0;
                    mission = i == 1 ? 1 : 0;
                    go([1, 3, 4, 1][i]);
                  },
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      svg(
                        ['collection', 'trophy', 'stats', 'style'][i],
                        small ? 23 : 26,
                        fg,
                      ),
                      const SizedBox(height: 7),
                      fit(
                        txt(
                          [
                            'Coleção',
                            'Conquistas',
                            'Estatísticas',
                            'Estilo',
                          ][i],
                          12,
                          w: 800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      if (h > 740)
        txt('SpiderClicker   ·   v1.0', 11, c: sub, w: 600, space: .5),
    ],
  );
  Widget hud(bool small) => Column(
    children: [
      Row(
        children: [
          icon('back', 'Início', () => go(-1)),
          Expanded(
            child: Column(
              children: [
                fit(
                  txt(
                    'Aranha ${stages[g.stage]}   ·   Nv. ${g.lv}   ·   ${g['xp'] % 100}/100 XP',
                    13,
                  ),
                ),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: g['xp'] % 100 / 100,
                  backgroundColor: colors.outlineVariant,
                ),
              ],
            ),
          ),
          icon('gear', 'Configurações', settings),
        ],
      ),
      fit(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            svg('silk', 30, fg),
            const SizedBox(width: 8),
            AnimatedSwitcher(
              duration: Duration(milliseconds: motion > 0 ? 100 : 0),
              child: Text(
                fmt(g.silk),
                key: ValueKey(g.silk),
                style: type(small ? 32 : 40, w: 900, space: -1, color: fg),
              ),
            ),
            const SizedBox(width: 8),
            txt('Seda', 16),
          ],
        ),
      ),
      fit(
        txt(
          '+$perTap por toque    ·    +${fmt(g.rate)}/s    ·    ${NumberFormat('0.#', locale).format(g.multi10 / 10)}× combo',
          15,
          w: 800,
        ),
      ),
      Press(
        tr('Eventos'),
        () {
          mission = 0;
          go(3);
        },
        SizedBox(
          height: 44,
          child: Center(
            child: fit(
              txt(
                g.silver
                    ? 'Mariposa prateada · ${(g.insectEnd - g.last + 999) ~/ 1000}s'
                    : g.active
                    ? '${events[g.event]} · ${(g.eventEnd - g.last + 999) ~/ 1000}s'
                    : g.boost > g.last
                    ? 'Seda ×2'
                    : '${en ? "Combo" : "Sequência"}  ${g.combo}   ·   ${en ? "Next moth" : "Mariposa em"} ${32 - g.taps % 32}',
                13,
                c: sub,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
