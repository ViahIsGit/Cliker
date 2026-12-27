part of 'main.dart';

extension Settings on Shell {
  void setOption(String key, int v) {
    g.opt[key] = v;
    if (ambient == 0) {
      wind.stop();
    } else if (!wind.isAnimating) {
      wind.repeat();
    }
    g.refresh();
    widget.vault.save(g);
  }

  void settings() => nav.currentState!.push(
    MaterialPageRoute(
      builder: (c) => ListenableBuilder(
        listenable: g,
        builder: (_, child) => Scaffold(
          appBar: AppBar(title: txt('Configurações', 20)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 44),
            children: [
              heading('Tema'),
              selectors(
                ['Claro', 'Escuro', 'Sistema'],
                g.opt['theme']!,
                (v) => setOption('theme', v),
              ),
              heading('Idioma'),
              selectors(
                ['Português', 'English'],
                g.opt['lang']!,
                (v) => setOption('lang', v),
              ),
              for (final pair in {
                'volume': 'Volume dos efeitos',
                'motion': 'Intensidade das animações',
              }.entries) ...[
                heading('${tr(pair.value)} · ${g.opt[pair.key]}%'),
                Slider(
                  value: g.opt[pair.key]!.toDouble(),
                  max: 100,
                  divisions: 20,
                  onChanged: (v) => setOption(pair.key, v.round()),
                ),
              ],
              for (final pair in {
                'haptic': 'Vibração',
                'reduce': 'Reduzir movimento',
                'intro': 'Abertura animada',
                'particles': 'Partículas',
                'battery': 'Economia de bateria',
                'detail': 'Cenários detalhados',
                'short': 'Abreviar números',
              }.entries)
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: fg,
                  activeThumbColor: colors.surface,
                  title: txt(pair.value, 16),
                  value: g.opt[pair.key] == 1,
                  onChanged: (v) => setOption(pair.key, v ? 1 : 0),
                ),
              heading('Progresso'),
              row(
                'Exportar progresso',
                note: 'Copiar para a área de transferência',
                action: () async {
                  await Clipboard.setData(ClipboardData(text: g.encode()));
                  toast('Progresso copiado');
                },
              ),
              row(
                'Importar progresso',
                note: 'Ler da área de transferência',
                action: () async {
                  try {
                    final save = Game.decode(
                      (await Clipboard.getData('text/plain'))!.text!,
                    );
                    confirm(
                      'Substituir progresso por ${save.name} · Nv. ${save.lv}?',
                      () => replace(save),
                    );
                  } catch (_) {
                    toast('Dados inválidos');
                  }
                },
              ),
              row(
                'Restaurar configurações',
                action: () {
                  g.opt = {...defaults};
                  setOption('theme', 0);
                },
              ),
              row(
                'Apagar progresso',
                action: () => confirm(
                  'Apagar todo o progresso deste dispositivo?',
                  () => replace(Game()),
                ),
              ),
              row(
                'Créditos e licenças',
                note: 'SpiderClicker · 1.0.0',
                action: credits,
              ),
            ],
          ),
        ),
      ),
    ),
  );
  void replace(Game save) {
    nav.currentState!.popUntil((r) => r.isFirst);
    g.removeListener(update);
    g = save;
    g.tick(now(), offline: true);
    notice = g.noticeId;
    g.addListener(update);
    trial = null;
    bursts.clear();
    go(-1);
    widget.vault.save(g, reset: true);
    setOption('theme', g.opt['theme']!);
    welcome();
  }

  void confirm(String title, VoidCallback yes) => showDialog<void>(
    context: ctx,
    builder: (_) => AlertDialog(
      title: txt(title, 19),
      actions: [
        TextButton(onPressed: close, child: txt('Cancelar', 16)),
        FilledButton(
          onPressed: () {
            close();
            yes();
          },
          child: txt('Confirmar', 16, c: colors.onPrimary),
        ),
      ],
    ),
  );
  void editName() {
    String name = g.name, title = g.title;
    sheet(
      'Editar perfil',
      () => [
        TextFormField(
          initialValue: name,
          maxLength: 20,
          onChanged: (s) => name = s,
          decoration: InputDecoration(labelText: tr('Nome')),
        ),
        TextFormField(
          initialValue: title,
          maxLength: 28,
          onChanged: (s) => title = s,
          decoration: InputDecoration(labelText: tr('Título')),
        ),
        button('Salvar', () {
          if (name.trim().isEmpty) return;
          g.name = name.trim();
          g.title = title.trim();
          g.refresh();
          close();
        }),
      ],
    );
  }

  void credits() => sheet(
    'Créditos e licenças',
    () => [
      svg('logo', 245, fg),
      txt(
        'Noto Emoji U+1F577 · Google LLC\nApache 2.0 · SVG adaptado para animação em tons de cinza.\n\nNunito Sans · The Nunito Sans Project Authors · SIL OFL 1.1',
        15,
      ),
      for (final path in [
        'spider/Apache.txt',
        'spider/LICENSE',
        'font/OFL.txt',
      ])
        row(
          path,
          action: () async {
            final s = await rootBundle.loadString('assets/$path');
            sheet(path, () => [SelectableText(s)]);
          },
        ),
      row(
        'Flutter',
        action: () => showLicensePage(
          context: ctx,
          applicationName: 'SpiderClicker',
          applicationVersion: '1.0.0',
        ),
      ),
    ],
  );
}
