part of 'main.dart';

extension Pages on Shell {
  Widget page(String title, List<Widget> children, {Widget? trailing}) =>
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
            child: Row(
              children: [
                icon('back', 'Início', () => go(-1)),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: fit(txt(title, 28, w: 900, space: -1)),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          Expanded(
            child: ListView(
              key: PageStorageKey('$tab-$category-$section-$mission'),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: children,
            ),
          ),
        ],
      );
  Widget row(
    String name, {
    String? note,
    Widget? image,
    Widget? end,
    VoidCallback? action,
  }) {
    final body = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      constraints: const BoxConstraints(minHeight: 52),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.outlineVariant, width: .7),
        ),
      ),
      child: Row(
        children: [
          if (image != null) ...[image, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                txt(name, 16, w: 800),
                if (note != null) txt(note, 13, c: sub, w: 600),
              ],
            ),
          ),
          if (end != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 115),
              child: fit(end),
            )
          else if (action != null)
            svg('next', 18, sub),
        ],
      ),
    );
    return action == null
        ? body
        : Press(tr('$name ${note ?? ''}'), action, body);
  }

  Widget heading(String s) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 6),
    child: txt(s, 19, w: 900),
  );
  Widget selectors(List<String> names, int current, ValueChanged<int> cb) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              for (int i = 0; i < names.length; i++)
                Expanded(
                  child: Press(
                    tr(names[i]),
                    () => cb(i),
                    Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: current == i ? colors.surface : null,
                      ),
                      child: fit(
                        txt(names[i], 14, w: 800, c: i == current ? fg : sub),
                      ),
                    ),
                    selected: current == i,
                  ),
                ),
            ],
          ),
        ),
      );
  Widget currency(String id, Object n) => fit(
    Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        svg(id, 20, fg),
        const SizedBox(width: 6),
        txt(fmt(n), 17, w: 900),
      ],
    ),
  );
  Widget shop() => page('Melhorias', [
    selectors(['Toque', 'Automação', 'Habilidades'], category, (i) {
      category = i;
      update();
    }),
    selectors(
      ['×1', '×10', '×100', 'Máx.'],
      [1, 10, 100, 1000].indexOf(count),
      (i) {
        count = [1, 10, 100, 1000][i];
        update();
      },
    ),
    for (int i = 0; i < 50; i++)
      if (group(i) == category) offer(i),
  ], trailing: Flexible(child: currency('silk', g.silk)));
  Widget offer(int i) {
    final n = g.level[i],
        locked = g.lv < g.requirement(i),
        cost = g.quote(i, count);
    return row(
      upgrades[i],
      image: svg('upgrade/$i', 42),
      note: locked
          ? 'Nv. ${g.requirement(i)} · Bloqueado'
          : 'Nv. $n   ·   +${fmt(g.effect(i, n))} ${unitName(i)}',
      end: locked
          ? svg('lock', 19, sub)
          : n >= g.limit(i)
          ? txt('Máx.', 13)
          : Opacity(
              opacity: g.silk < cost.$2 ? 0.55 : 1,
              child: currency('silk', cost.$1 == 0 ? g.price(i, n) : cost.$2),
            ),
      action: () => detail(i),
    );
  }

  String unitName(int i) => ['/toque', '/s', ''][group(i)];
  String benefit(int i) => group(i) == 2
      ? skillInfo[i - 18]
      : i == 6
      ? 'Chance de golpe duplo +1% por nível (até 50%)'
      : i == 7
      ? 'Chance de golpe triplo +1% por nível (até 50%)'
      : group(i) == 0
      ? 'Aumenta a Seda por toque'
      : 'Produz Seda automaticamente';
  void detail(int i) => sheet(upgrades[i], () {
    final n = g.level[i], cost = g.quote(i, count);
    return [
      svg('upgrade/$i', 88),
      txt(benefit(i), 16, align: TextAlign.center),
      txt(
        'Nv. $n   ·   ${fmt(g.effect(i, n))}  ›  ${fmt(g.effect(i, min(n + max(cost.$1, 1), g.limit(i))))} ${unitName(i)}',
        18,
      ),
      selectors(
        ['×1', '×10', '×100', 'Máx.'],
        [1, 10, 100, 1000].indexOf(count),
        (v) {
          count = [1, 10, 100, 1000][v];
          g.refresh();
        },
      ),
      currency('silk', g.silk),
      button(
        n == g.limit(i)
            ? 'Máx.'
            : g.lv < g.requirement(i)
            ? 'Requer nível ${g.requirement(i)}'
            : cost.$1 == 0
            ? 'Seda insuficiente'
            : 'Comprar ×${cost.$1}  ·  ${fmt(cost.$2)}',
        g.lv >= g.requirement(i) && cost.$1 > 0 && cost.$2 <= g.silk
            ? () {
                if (g.buy(i, count)) {
                  feedback(1);
                  close();
                }
              }
            : null,
      ),
    ];
  });
  Widget collection() => page('Coleção', [
    selectors(['Evolução', 'Estilo', 'Ambientes'], section, (i) {
      trial = null;
      section = i;
      update();
    }),
    if (section != 2)
      Center(
        child: Spider(
          size: 164,
          look: [...g.look]
            ..setAll(
              trial == null ? 0 : trial! ~/ 5,
              trial == null ? [] : [trial!],
            ),
          stage: g.stage,
          transform: g.transform,
          intensity: ambient,
        ),
      ),
    if (section == 0) ...[
      txt('Aranha ${stages[g.stage]}', 22, w: 900, align: TextAlign.center),
      txt(
        'Seda ×${g.stage + 1}   ·   ${g['shards']} fragmentos',
        15,
        c: sub,
        align: TextAlign.center,
      ),
      const SizedBox(height: 16),
      if (g.stage < 9)
        button(
          'Evoluir  ·  ${fmt(g.evolutionCost)} fragmentos',
          g['shards'] >= g.evolutionCost
              ? () {
                  feedback(2);
                  g.evolve();
                }
              : null,
          symbol: 'cocoon',
        ),
      heading('Metamorfoses'),
      for (int i = 0; i < 10; i++)
        row(
          stages[i],
          image: Spider(size: 54, stage: i),
          end: txt('×${i + 1}', 16, c: i <= g.stage ? fg : sub),
          note: i <= g.stage
              ? 'Desbloqueada'
              : '${fmt(Game.shardCosts[i])} fragmentos',
        ),
    ],
    if (section == 1) ...[
      button('Salvar conjunto', () {
        if (!g.favorites.any((a) => listEqualsInt(a, g.look))) {
          g.favorites.add([...g.look]);
          g.refresh();
        }
        toast('Conjunto salvo');
      }, primary: false),
      if (g.favorites.isNotEmpty)
        SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final l in g.favorites)
                Press(tr('Usar conjunto'), () {
                  g.look = [...l];
                  g.refresh();
                }, Spider(size: 80, look: l, stage: g.stage)),
            ],
          ),
        ),
      for (int i = 0; i < 30; i++) ...[
        if (i % 5 == 0)
          heading(
            ['Cabeça', 'Rosto', 'Pescoço', 'Asas', 'Órbita', 'Emblema'][i ~/ 5],
          ),
        row(
          wear[i],
          note: grades[rarity[i]],
          image: frame(i),
          end: g.look.contains(i)
              ? svg('check', 22, fg)
              : g.owned.contains(i)
              ? txt('Usar', 14)
              : rarity[i] == 5
              ? txt('?', 18)
              : currency('gem', costumeCost(i)),
          action: () => tryOn(i),
        ),
      ],
    ],
    if (section == 2)
      for (int i = 0; i < 10; i++)
        row(
          environments[i],
          image: Container(
            color: colors.surface,
            child: svg('scene/$i', 78, fg),
          ),
          note: i > g.stage
              ? 'Aranha ${stages[i]}'
              : g['scene'] == i
              ? 'Em uso'
              : 'Usar',
          action: () => sheet(
            environments[i],
            () => [
              svg('scene/$i', 280, fg),
              button(
                i <= g.stage ? 'Usar' : 'Aranha ${stages[i]}',
                i <= g.stage
                    ? () {
                        g['scene'] = i;
                        g.refresh();
                        close();
                        go(2);
                      }
                    : null,
              ),
            ],
          ),
        ),
  ], trailing: currency('gem', g['gems']));
  bool listEqualsInt(List<int> a, List<int> b) => a.join(',') == b.join(',');
  int costumeCost(int i) => [2, 5, 10, 20, 35, 0][rarity[i]];
  Widget frame(int i) => Container(
    decoration: BoxDecoration(
      border: Border.all(
        width: 1 + rarity[i] * .35,
        color: rarity[i] < 2 ? colors.outlineVariant : sub,
      ),
      borderRadius: BorderRadius.circular(4 + rarity[i] * 4),
    ),
    child: Spider(
      size: 62,
      look: List.generate(6, (s) => s == i ~/ 5 ? i : -1),
      stage: g.stage,
    ),
  );
  void tryOn(int i) {
    trial = i;
    update();
    sheet(wear[i], () {
      final have = g.owned.contains(i), using = g.look.contains(i);
      return [
        Spider(
          size: 200,
          look: [...g.look]..[i ~/ 5] = i,
          stage: g.stage,
          intensity: ambient,
        ),
        txt(grades[rarity[i]], 16),
        currency('gem', g['gems']),
        button(
          have
              ? using
                    ? 'Remover'
                    : 'Usar'
              : rarity[i] == 5
              ? 'Capture mariposas'
              : 'Comprar · ${costumeCost(i)} cristais',
          have || rarity[i] < 5 && g['gems'] >= costumeCost(i)
              ? () {
                  if (!have) {
                    g['gems'] -= costumeCost(i);
                    g.owned.add(i);
                  }
                  g.look[i ~/ 5] = using ? -1 : i;
                  g.check();
                  feedback(1);
                  close();
                }
              : null,
        ),
      ];
    }).whenComplete(() {
      trial = null;
      update();
    });
  }

  Widget missions() => page('Missões', [
    selectors(['Desafios', 'Conquistas'], mission, (i) {
      mission = i;
      update();
    }),
    if (mission == 0) ...[
      quest('gift', 'Recompensa diária', 1, 1, '20 × toque · 2 cristais'),
      quest(
        'daily',
        'Teia do dia',
        g['dayTaps'],
        g.dailyTarget,
        'Toques · ${g.dailyReward} cristais',
      ),
      quest(
        'weekly',
        'Caçada semanal',
        g['weekBugs'],
        20,
        'Insetos · 5 fragmentos',
      ),
      quest('challenge', 'Sem parar', g['best'], 250, 'Combo · 25 cristais'),
      row(
        'Sincronizar desafio',
        note: 'Sites · 00h UTC',
        image: svg('web', 26, fg),
        action: sync,
      ),
      heading('Minijogos'),
      for (int i = 0; i < 4; i++)
        row(
          games[i],
          image: svg(['bug/4', 'web', 'gem', 'mark'][i], 30, fg),
          note: g.scores[i].isEmpty
              ? 'Jogar'
              : 'Recorde · ${g.scores[i].first}',
          action: () => mini(i),
        ),
      heading('Eventos'),
      row(
        'Mariposa prateada',
        image: svg('bug/5', 36),
        note: 'A cada 32 toques · ${5 + g.level[18]} s',
      ),
      for (int i = 0; i < 5; i++)
        row(
          events[i],
          note: eventRules[i],
          end: txt(
            g.active && g.event == i
                ? 'Ativo'
                : i == 3
                ? '12 s'
                : '20 s',
            13,
          ),
        ),
    ] else ...[
      heading('${g.medalCount} / 80'),
      LinearProgressIndicator(value: g.medalCount / 80),
      const SizedBox(height: 16),
      GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 8,
          mainAxisExtent: 136,
        ),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 80,
        itemBuilder: (_, i) {
          final done = g.medals[i] != 0, secret = i % 8 == 7 && !done;
          final title = secret ? 'Secreta' : medalName(i);
          return Press(
            tr(title),
            () => sheet(
              title,
              () => [
                svg('medal/$i', 126),
                txt(
                  '${tr(labels[i ~/ 8])}   ·   ${fmt(g.progress(i))} / ${fmt(g.target(i))}',
                  16,
                ),
                currency('gem', 1 + i % 8),
                if (done) txt(date(g.medals[i]), 14),
              ],
            ),
            Column(
              children: [
                Opacity(opacity: done ? 1 : .38, child: svg('medal/$i', 80)),
                fit(txt(title, 13)),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: min(1, g.progress(i) / g.target(i)),
                  backgroundColor: colors.outlineVariant,
                ),
              ],
            ),
          );
        },
      ),
    ],
  ], trailing: currency('gem', g['gems']));
  Widget quest(String key, String title, int n, int maxN, String reward) {
    final done = g[key] > 0;
    return row(
      title,
      image: svg(
        done
            ? 'check'
            : key == 'gift'
            ? 'gift'
            : 'mark',
        26,
        fg,
      ),
      note: reward,
      end: txt(
        done
            ? 'Recebido'
            : n >= maxN
            ? 'Recolher'
            : '$n / $maxN',
        14,
        c: done ? sub : fg,
      ),
      action: done || n < maxN
          ? null
          : () {
              g.claim(key);
              feedback(1);
            },
    );
  }

  Future<void> sync() async {
    try {
      final r = await http
          .get(
            Uri.parse(
              'https://spiderclicker-teia.squaregate5.chatgpt.site/v1/daily',
            ),
          )
          .timeout(const Duration(seconds: 5));
      final d = jsonDecode(r.body);
      if (d['day'] != g.day ||
          d['target'] != g.dailyTarget ||
          d['reward'] != g.dailyReward) {
        throw const FormatException();
      }
      toast('Desafio confirmado');
    } catch (_) {
      toast('Sites indisponível · desafio local ativo');
    }
  }

  String date(int stamp) =>
      DateFormat.yMd(locale).format(DateTime.fromMillisecondsSinceEpoch(stamp));
  Widget profile() => page('Perfil', [
    Center(
      child: Spider(
        size: 128,
        look: g.look,
        stage: g.stage,
        intensity: ambient,
      ),
    ),
    row(
      g.name,
      note: '${g.title.isEmpty ? stages[g.stage] : g.title}  ·  Nv. ${g.lv}',
      action: editName,
    ),
    if (g.medalCount > 0)
      SizedBox(
        height: 64,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (int i = 0; i < 80; i++)
              if (g.medals[i] != 0) svg('medal/$i', 52),
          ],
        ),
      ),
    row(
      'Renascimento',
      image: svg('mark', 32, fg),
      note: '${g['essence']} Essência de Seda',
      action: prestige,
    ),
    heading('Estatísticas'),
    row('Início', end: txt(date(g.start), 15)),
    row(
      'Tempo de jogo',
      end: txt(
        Duration(milliseconds: g['time']).toString().split('.').first,
        15,
      ),
    ),
    for (int i = 0; i < 10; i++)
      row(labels[i], end: txt(fmt(i == 1 ? g.total : g.progress(i * 8)), 16)),
    row('Seda gasta', end: txt(fmt(g.spent), 16)),
    row('Produção recorde', end: txt('${fmt(g.peak)}/s', 16)),
    row('Conquistas', end: txt('${g.medalCount}/80', 16)),
    heading('Seda por minuto'),
    if (g.history.length < 2)
      row('Jogue por dois minutos', image: svg('empty', 52, sub))
    else
      chart(),
    heading('Ranking local'),
    for (int i = 0; i < 4; i++)
      row(
        games[i],
        note: g.scores[i].isEmpty
            ? 'Sem partidas'
            : g.scores[i]
                  .asMap()
                  .entries
                  .map((e) => '${e.key + 1}º  ${e.value}')
                  .join('    '),
        action: () => mini(i),
      ),
    row('Créditos e licenças', action: credits),
  ], trailing: icon('gear', 'Configurações', settings));
  Widget chart() {
    final values = g.history.map(BigInt.parse).toList();
    final base = values.first;
    final points = [
      for (int i = 0; i < values.length; i++)
        '${300 * i / (values.length - 1)},${92 - ((values[i] - base) * b(84) ~/ (values.last - base + one)).toInt()}',
    ].join(' ');
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 100"><polyline points="$points" fill="none" stroke="#191919" stroke-width="2"/></svg>',
      colorFilter: ColorFilter.mode(fg, BlendMode.srcIn),
    );
  }

  void prestige() => sheet(
    'Renascimento',
    () => [
      txt('${g['essence']} Essência de Seda', 16),
      SizedBox(
        height: 280,
        child: InteractiveViewer(
          maxScale: 4,
          child: Center(
            child: SizedBox.square(
              dimension: 270,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  svg('lace', 248, sub),
                  svg('silk', 40, fg),
                  for (int i = 0; i < 8; i++)
                    Transform.translate(
                      offset: Offset.fromDirection(i * pi / 4 - pi / 2, 111),
                      child: Press(
                        tr(branches[i]),
                        () => branchSheet(i),
                        CircleAvatar(
                          backgroundColor: fg,
                          radius: 23,
                          child: svg(
                            [
                              'up',
                              'bolt',
                              'gear',
                              'gem',
                              'silk',
                              'stats',
                              'cocoon',
                              'star',
                            ][i],
                            23,
                            colors.surface,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      for (int i = 0; i < 8; i++)
        row(
          branches[i],
          image: svg(
            ['up', 'bolt', 'gear', 'gem', 'silk', 'stats', 'cocoon', 'star'][i],
            22,
            fg,
          ),
          note: perks[i],
          end: txt('Nv. ${g.tree[i]}', 15),
          action: () => branchSheet(i),
        ),
      txt(
        'Você perde o saldo de Seda, melhorias da loja, combo, carga, capturas pendentes e efeitos temporários. Mantém nível, XP, evolução, cristais, fragmentos, ambientes, cosméticos, conquistas, missões, estatísticas, essência e árvore.',
        15,
      ),
      button(
        g.essence > 0 ? 'Renascer · +${g.essence}' : 'Requer 1.000.000 de Seda',
        g.essence == 0
            ? null
            : () => confirm('Renascer?', () {
                g.rebirth();
                close();
                feedback(2);
              }),
      ),
    ],
  );
  void branchSheet(int i) => sheet(
    branches[i],
    () => [
      txt(perks[i], 16),
      button(
        'Melhorar · ${g.tree[i] + 1}',
        g['essence'] > g.tree[i]
            ? () {
                g.branch(i);
                close();
              }
            : null,
      ),
    ],
  );
  void mini(int i) => nav.currentState!.push(
    MaterialPageRoute(builder: (_) => Mini(i, g, feedback, tr)),
  );
}
