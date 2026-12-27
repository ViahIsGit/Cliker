import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog.dart';

int now() => DateTime.now().millisecondsSinceEpoch;
final zero = BigInt.zero, one = BigInt.one;
BigInt b(int n) => BigInt.from(n);
const defaults = <String, int>{
  'theme': 0,
  'volume': 50,
  'haptic': 1,
  'motion': 100,
  'reduce': 0,
  'particles': 1,
  'battery': 0,
  'detail': 1,
  'short': 1,
  'lang': 0,
  'intro': 1,
};
const dayMs = 86400000;

class Game extends ChangeNotifier {
  Game({int? time, Random? random}) : rng = random ?? Random() {
    start = last = time ?? now();
    nextEvent = last + 60000;
    calendar(last);
  }
  final Random rng;
  BigInt silk = zero,
      total = zero,
      spent = zero,
      peak = zero,
      remainder = zero,
      away = zero;
  late int start, last, nextEvent;
  int combo = 0,
      lastTap = 0,
      frenzy = 0,
      boost = 0,
      insectEnd = 0,
      eventEnd = 0,
      event = -1,
      bug = 0,
      charge = 0,
      day = -1,
      week = -1;
  double x = .2, y = .35;
  String name = 'Aracne', title = '', notice = '';
  int noticeId = 0, jump = 0, transform = 0;
  List<int> level = List.filled(50, 0),
      tree = List.filled(8, 0),
      look = List.filled(6, -1);
  List<List<int>> favorites = [];
  List<List<int>> scores = List.generate(4, (_) => []);
  List<String> history = [];
  List<int> medals = List.filled(80, 0);
  Set<int> owned = {};
  Map<String, int> opt = {...defaults};
  Map<String, int> values = {
    for (final key
        in 'taps best bugs buys stage rebirth games moth xp gems shards essence scene time dayTaps weekBugs daily weekly gift challenge tapCarry dewAt'
            .split(' '))
      key: 0,
  };
  int operator [](String k) => values[k]!;
  void operator []=(String k, int v) => values[k] = v;
  int get stage => this['stage'];
  int get taps => this['taps'];
  int get lv => 1 + this['xp'] ~/ 100;
  int get medalCount => medals.where((e) => e > 0).length;
  int get dailyTarget => 64 + (day * 37 % 7) * 16;
  int get dailyReward => 3 + day % 3;
  void calendar(int t) {
    int d = t ~/ dayMs, w = (d + 3) ~/ 7;
    if (d > day) {
      day = d;
      this['dayTaps'] = this['daily'] = this['gift'] = 0;
    }
    if (w > week) {
      week = w;
      this['weekBugs'] = this['weekly'] = 0;
    }
  }

  void say(String s) {
    notice = s;
    noticeId++;
  }

  void refresh() => notifyListeners();
  int get multi10 => combo >= 500
      ? 100
      : combo >= 250
      ? 80
      : combo >= 100
      ? 50
      : combo >= 50
      ? 30
      : combo >= 25
      ? 20
      : combo >= 10
      ? 15
      : 10;
  bool get raging => frenzy > last;
  bool get silver => bug == 5 && last < insectEnd;
  bool get active => last < eventEnd;
  bool get visible => last < insectEnd;
  int get cap => 8 + 2 * tree[5] + level[22];
  int get seconds => 15 + level[20] + 2 * tree[7];
  int get essence => silk < b(1000000) ? 0 : silk.toString().length - 6;
  // A short first session, followed by longer-term metamorphoses.
  static const shardCosts = [0, 3, 9, 22, 52, 120, 290, 680, 1600, 3800];
  int get evolutionCost => stage == 9 ? 0 : shardCosts[stage + 1];
  int requirement(int i) => 1 + rank(i) * 2 + (group(i) == 2 ? 2 : 0);
  int limit(int i) =>
      group(i) == 2 ? [15, 20, 30, 100, 40, 20, 25][i - 18] : 1000;
  BigInt effect(int i, int n) {
    if (group(i) == 2) return b(n * [1, 5, 1, 5, 1, 100, 2][i - 18]);
    return b(5).pow(rank(i)) * b(n);
  }

  final prices = List.generate(50, (_) => <BigInt>[]);
  BigInt price(int i, int n) {
    final p = prices[i];
    if (p.isEmpty) p.add(b([10, 20, 200][group(i)]) * b(7).pow(rank(i)));
    while (p.length <= n) {
      p.add((p.last * b(115) + b(99)) ~/ b(100));
    }
    return p[n];
  }

  (int, BigInt) quote(int i, int count) {
    BigInt sum = zero;
    int n = 0;
    while (n < count && level[i] + n < limit(i)) {
      final next = sum + price(i, level[i] + n);
      if (count == 1000 && next > silk) break;
      sum = next;
      n++;
    }
    return (n, sum);
  }

  int get next {
    int j = -1;
    for (int i = 0; i < 50; i++) {
      if (level[i] < limit(i) &&
          lv >= requirement(i) &&
          (j < 0 || price(i, level[i]) < price(j, level[j]))) {
        j = i;
      }
    }
    return j;
  }

  bool buy(int i, int count) {
    final (n, sum) = quote(i, count);
    if (n == 0 || lv < requirement(i) || silk < sum) return false;
    silk -= sum;
    spent += sum;
    level[i] += n;
    this['buys'] += n;
    jump++;
    check();
    return true;
  }

  // Fixed point: 400 units per silk before combo, 4,000 after combo.
  BigInt power(int g) => rawPower(g) ~/ b(400);
  BigInt rawPower(int g) {
    var s = g == 0 ? one : zero;
    for (int i = 0; i < 50; i++) {
      if (level[i] > 0 && group(i) == g) s += effect(i, level[i]);
    }
    return s *
        b(4 + tree[g * 2]) *
        b(5 + tree[4]) *
        b(20 + level[21]) *
        b(1 + stage);
  }

  BigInt get tapValue => rawTap ~/ b(4000);
  BigInt get rawTap =>
      rawPower(0) *
      b(
        (raging ? 3 : 1) *
            (boost > last ? 2 : 1) *
            (active && event == 2 ? 3 : 1) *
            max(multi10, active && event == 4 ? 50 : 10),
      );
  BigInt get rate => power(1) * b(active && event == 1 ? 5 : 1);
  void earn(BigInt n) {
    silk += n;
    total += n;
  }

  void tick(int t, {bool offline = false, bool notify = true}) {
    if (offline) away = zero;
    if (t <= last) return;
    calendar(t);
    final delta = t - last;
    final elapsed = min(delta, cap * 3600000);
    final extra = event == 1 ? min(elapsed, max(0, eventEnd - last)) * 4 : 0;
    final amount = rawPower(1) * b(elapsed + extra) + remainder;
    remainder = amount % b(400000);
    earn(amount ~/ b(400000));
    if (offline) {
      away = amount ~/ b(400000);
    } else {
      this['time'] += delta;
      if (t ~/ 60000 != last ~/ 60000) {
        history.add(total.toString());
        if (history.length > 24) history.removeAt(0);
      }
    }
    final decay = lastTap + 1500 + level[23] * 100;
    final step = 100 + tree[1] * 10;
    int lost = max(0, (t - decay) ~/ step) - max(0, (last - decay) ~/ step);
    combo = max(0, combo - lost);
    last = t;
    if (!offline && t >= nextEvent && t - lastTap < 30000) {
      event = rng.nextInt(5);
      eventEnd = t + (event == 3 ? 12000 : 20000);
      nextEvent = t + 75000 + rng.nextInt(45000);
      if (event == 0 && !silver) spawn(rng.nextInt(5));
      say(events[event]);
    }
    if (!offline &&
        active &&
        event == 0 &&
        !visible &&
        last - insectEnd > 1200) {
      spawn(rng.nextInt(5));
    }
    if (notify) check();
  }

  void dew() {
    if (last < this['dewAt']) return;
    this['dewAt'] = last + 90000;
    this['gems']++;
    this['xp'] += 5 + this['scene'];
    say('+1 cristal · +${5 + this['scene']} XP');
    check();
  }

  void spawn(int kind) {
    bug = kind;
    x = rng.nextBool() ? 0.16 : .84;
    y = .24 + .49 * rng.nextDouble();
    insectEnd = last + 5000 + level[18] * 1000;
    if (rng.nextInt(100) < level[19] * 5) capture(auto: true);
  }

  BigInt touch(int t) {
    if (t > last) tick(t, notify: false);
    lastTap = last;
    combo++;
    this['best'] = max(this['best'], combo);
    this['taps']++;
    this['dayTaps']++;
    this['xp'] += 1 + tree[6];
    charge = min(64, charge + 1);
    if (taps % 32 == 0) {
      spawn(5);
    } else if (taps % 13 == 0 && !visible) {
      spawn(rng.nextInt(5));
    }
    if (taps % 64 == 0) this['shards']++;
    var gain = rawTap;
    if (level[7] > 0 && rng.nextInt(100) < min(50, level[7])) gain *= b(3);
    if (level[6] > 0 && rng.nextInt(100) < min(50, level[6])) gain *= b(2);
    gain += b(this['tapCarry']);
    this['tapCarry'] = (gain % b(4000)).toInt();
    gain = gain ~/ b(4000);
    earn(gain);
    check();
    return gain;
  }

  void rage() {
    if (charge == 64 && !raging) {
      charge = 0;
      frenzy = last + 1000 * seconds;
      check();
    }
  }

  void cocoon() {
    if (!active || event != 3) return;
    eventEnd = last;
    this['shards'] += 2;
    say('+2 fragmentos');
    check();
  }

  void capture({bool auto = false}) {
    if (!visible) return;
    this['bugs']++;
    this['weekBugs']++;
    var n = tapValue * b(8);
    String msg = '+8 × toque';
    if (silver) {
      this['moth']++;
      this['shards']++;
      this['xp'] += 25;
      msg = '+1 fragmento · +25 XP';
      switch (rng.nextInt(5)) {
        case 0:
          boost = last + 15000;
          msg = 'Seda ×2 · 15 s';
        case 1:
          n *= b(10);
          msg = '+80 × toque';
        case 2:
          this['gems'] += 3;
          msg = '+3 cristais';
        case 3:
          final rare = [
            for (int i = 0; i < 30; i++)
              if (rarity[i] >= 2 && !owned.contains(i)) i,
          ];
          if (rare.isNotEmpty) {
            int k = rare[rng.nextInt(rare.length)];
            owned.add(k);
            msg = wear[k];
          }
      }
    }
    if (rng.nextInt(100) < 15 + tree[3] * 3 + level[24] * 2) {
      this['gems']++;
      msg += ' · +1 cristal';
    }
    earn(n);
    insectEnd = last;
    say(msg);
    if (active && event == 0 && !auto) spawn(rng.nextInt(5));
    check();
  }

  void evolve() {
    if (stage == 9 || this['shards'] < evolutionCost) return;
    this['shards'] -= evolutionCost;
    this['stage']++;
    transform++;
    this['gems'] += stage;
    check();
  }

  void rebirth() {
    if (essence == 0) return;
    this['essence'] += essence;
    this['rebirth']++;
    silk = remainder = zero;
    this['tapCarry'] = 0;
    level.fillRange(0, 50, 0);
    combo = charge = insectEnd = frenzy = boost = eventEnd = 0;
    nextEvent = last + 60000;
    check();
  }

  void branch(int i) {
    if (this['essence'] <= tree[i]) return;
    this['essence'] -= tree[i] + 1;
    tree[i]++;
    check();
  }

  void finish(int i, int score) {
    this['games']++;
    scores[i].add(score);
    scores[i].sort((a, b) => b.compareTo(a));
    if (scores[i].length > 5) scores[i].removeLast();
    earn(power(0) * b(score * 3));
    this['xp'] += score;
    this['gems'] += score ~/ 10;
    check();
  }

  int progress(int i) => [
    taps,
    total > b(1000000000000) ? 1000000000000 : total.toInt(),
    this['best'],
    this['bugs'],
    this['buys'],
    stage,
    this['rebirth'],
    owned.length,
    this['games'],
    this['moth'],
  ][i ~/ 8];
  int target(int i) => goals[i ~/ 8][i % 8];
  void check() {
    final speed = rate;
    if (speed > peak) peak = speed;
    for (int g = 0; g < 10; g++) {
      final current = progress(g * 8);
      for (int i = g * 8; i < g * 8 + 8; i++) {
        if (medals[i] == 0 && current >= target(i)) {
          medals[i] = last;
          this['gems'] += i % 8 + 1;
          say('★  ${medalName(i)}');
        }
      }
    }
    refresh();
  }

  bool get news =>
      this['gift'] == 0 ||
      this['daily'] == 0 && this['dayTaps'] >= dailyTarget ||
      this['weekly'] == 0 && this['weekBugs'] >= 20;
  void claim(String key) {
    if (this[key] != 0) return;
    switch (key) {
      case 'gift':
        this['gems'] += 2;
        earn(power(0) * b(20));
      case 'daily':
        if (this['dayTaps'] < dailyTarget) return;
        this['gems'] += dailyReward;
      case 'weekly':
        if (this['weekBugs'] < 20) return;
        this['shards'] += 5;
      case 'challenge':
        if (this['best'] < 250) return;
        this['gems'] += 25;
      default:
        return;
    }
    this[key] = 1;
    check();
  }

  String encode() => jsonEncode({
    'v': 2,
    'values': values,
    'opt': opt,
    'silk': '$silk',
    'total': '$total',
    'spent': '$spent',
    'peak': '$peak',
    'remainder': '$remainder',
    'level': level,
    'tree': tree,
    'look': look,
    'owned': owned.toList(),
    'favorites': favorites,
    'scores': scores,
    'history': history,
    'medals': medals,
    'name': name,
    'title': title,
    'x': x,
    'y': y,
    'timers': [
      start,
      last,
      nextEvent,
      combo,
      lastTap,
      frenzy,
      boost,
      insectEnd,
      eventEnd,
      event,
      bug,
      charge,
      day,
      week,
    ],
  });
  static Game decode(String raw) {
    if (raw.length > 200000) throw const FormatException();
    final d = jsonDecode(raw);
    void ensure(bool ok) {
      if (!ok) throw const FormatException('Save inválido');
    }

    ensure(d['v'] == 2 || d['v'] == 1);
    if (d['v'] == 1) {
      d['silk'] = d['balance'].toString();
      d['favorites'] ??= [];
      d['history'] ??= [];
    }
    final g = Game();
    int numIn(dynamic n, [int min = 0, int max = 9007199254740991]) {
      ensure(n is int && n >= min && n <= max);
      return n;
    }

    List<int> list(
      dynamic a,
      int length, [
      int low = 0,
      int high = 9007199254740991,
    ]) {
      ensure(a is List && a.length == length);
      return [for (final v in a) numIn(v, low, high)];
    }

    BigInt big(dynamic n) {
      ensure(n is String && RegExp(r'^\d{1,512}$').hasMatch(n));
      return BigInt.parse(n);
    }

    for (final k in g.values.keys) {
      g[k] = numIn(d['values'][k] ?? 0);
    }
    ensure(g.stage <= 9 && g['scene'] <= g.stage);
    for (final k in defaults.keys) {
      g.opt[k] = numIn(
        d['opt'][k] ?? defaults[k],
        0,
        k == 'theme'
            ? 2
            : ['motion', 'volume'].contains(k)
            ? 100
            : 1,
      );
    }
    g.silk = big(d['silk']);
    g.total = big(d['total']);
    g.spent = big(d['spent']);
    g.peak = big(d['peak']);
    g.remainder = big(d['remainder'] ?? '0');
    if (d['values']['tapCarry'] == null) g.remainder *= b(400);
    ensure(g.remainder < b(400000) && g['tapCarry'] < 4000);
    g.level = list(d['level'], 50, 0, 1000);
    g.tree = list(d['tree'], 8, 0, 100000);
    for (int i = 0; i < 50; i++) {
      ensure(g.level[i] <= g.limit(i));
    }
    g.owned = list(d['owned'], d['owned'].length, 0, 29).toSet();
    List<int> outfit(dynamic a) {
      final l = list(a, 6, -1, 29);
      for (int i = 0; i < 6; i++) {
        ensure(l[i] == -1 || l[i] ~/ 5 == i && g.owned.contains(l[i]));
      }
      return l;
    }

    g.look = outfit(d['look']);
    g.favorites = [for (final row in d['favorites']) outfit(row)];
    g.scores = [
      for (final row in d['scores']) list(row, row.length, 0, 1000000),
    ];
    ensure(g.scores.length == 4);
    g.history = [for (final n in d['history']) big(n).toString()];
    ensure(g.history.length <= 24 && g.scores.every((s) => s.length <= 5));
    for (int i = 1; i < g.history.length; i++) {
      ensure(big(g.history[i]) >= big(g.history[i - 1]));
    }
    g.medals = list(d['medals'], 80, 0, 8640000000000000);
    g.name = d['name'];
    g.title = d['title'];
    ensure(g.name.length <= 100 && g.title.length <= 100);
    g.x = d['x'].toDouble();
    g.y = d['y'].toDouble();
    ensure(g.x >= 0 && g.x <= 1 && g.y >= 0 && g.y <= 1);
    final t = list(d['timers'], 14, -1);
    g.start = t[0];
    g.last = t[1];
    g.nextEvent = t[2];
    g.combo = t[3];
    g.lastTap = t[4];
    g.frenzy = t[5];
    g.boost = t[6];
    g.insectEnd = t[7];
    g.eventEnd = t[8];
    g.event = t[9];
    g.bug = t[10];
    g.charge = t[11];
    g.day = t[12];
    g.week = t[13];
    ensure(
      g.start >= 0 &&
          g.start <= 8640000000000000 &&
          g.last >= 0 &&
          g.last <= 8640000000000000 &&
          g.combo >= 0 &&
          g.event < 5 &&
          g.bug >= 0 &&
          g.bug <= 5 &&
          g.charge >= 0 &&
          g.charge <= 64,
    );
    return g;
  }
}

class Vault {
  final SharedPreferences prefs;
  Vault(this.prefs);
  Game read() {
    for (final k in ['live', 'reserve']) {
      try {
        return Game.decode(prefs.getString(k)!);
      } catch (_) {}
    }
    return Game();
  }

  Future<void> pending = Future.value();
  bool failed = false;
  Future<void> save(Game g, {bool reset = false}) {
    final data = g.encode();
    pending = pending
        .then((_) async {
          final old = prefs.getString('live');
          if (reset) {
            await prefs.remove('reserve');
          } else if (old != null) {
            try {
              Game.decode(old);
              await prefs.setString('reserve', old);
            } catch (_) {}
          }
          failed = !await prefs.setString('live', data);
        })
        .catchError((Object e) {
          failed = true;
        });
    return pending;
  }
}
