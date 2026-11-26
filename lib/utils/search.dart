// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/utils/search.dart - search helpers (Arabic spellings of game names) + series grouping.
import '../models/game.dart';

String v1(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]+'), '');

const Map<String, String> arabicNames = {
  'سبايدرمان': 'spider-man',
  'سبايدر مان': 'spider-man',
  'لاست اوف اس': 'last of us',
  'ذا لاست اوف اس': 'last of us',
  'انشارتد': 'uncharted',
  'جود اوف وور': 'god of war',
  'راتشيت': 'ratchet',
  'ريد ديد': 'red dead',
  'جي تي ايه': 'grand theft auto',
  'جتا': 'grand theft auto',
  'ويتشر': 'witcher',
  'الدن رينج': 'elden ring',
  'ماينكرافت': 'minecraft',
  'ريزدنت ايفل': 'resident evil',
  'سايبربانك': 'cyberpunk',
  'فورتنايت': 'fortnite',
  'مورتال كومبات': 'mortal kombat',
  'تيكن': 'tekken',
  'هوجوورتس': 'hogwarts',
  'باتلفيلد': 'battlefield',
  'كول اوف ديوتي': 'call of duty',
  'فالورانت': 'valorant',
  'ستيلار بليد': 'stellar blade',
  'سايلنت هيل': 'silent hill',
};

/// Search terms for a typed query (the query itself + Arabic name matches).
List<String> searchTerms(String query) {
  final q = query.trim().toLowerCase();
  final terms = <String>[v1(q)];
  arabicNames.forEach((ar, en) {
    if (q.contains(ar)) terms.add(v1(en));
  });
  return terms.where((t) => t.isNotEmpty).toList();
}

bool matchesQuery(Game g, List<String> terms) {
  if (terms.isEmpty) return true;
  final t = v1(g.title);
  final tag = v1(g.tagline);
  return terms.any((x) => t.contains(x) || tag.contains(x));
}

class Series {
  final String key;
  final String name;
  final List<Game> games;
  const Series(this.key, this.name, this.games);
}

final _edition = RegExp(
  r"\b(goty|definitive|remastered|remaster|complete|enhanced|anniversary|ultimate|special|collector'?s|standard|edition|legacy|hd|vr|goty edition)\b",
  caseSensitive: false,
);
final _roman = RegExp(r'^(i|ii|iii|iv|v|vi|vii|viii|ix|x)$');

String _seriesKey(String title) {
  var a = title
      .toLowerCase()
      .replaceAll(RegExp(r'[™®©:’\-–—]'), ' ')
      .replaceAll(RegExp(r'\([^)]*\)'), ' ')
      .replaceAll(_edition, ' ');
  final parts = a.split(RegExp(r"[^a-z0-9']+")).where((s) => s.isNotEmpty);
  const stop = {'the', 'a', 'of'};
  return parts
      .where(
        (m) =>
            !stop.contains(m) &&
            !RegExp(r'^\d+$').hasMatch(m) &&
            !_roman.hasMatch(m),
      )
      .take(2)
      .join(' ');
}

/// Series and collections: games that share the same first two key words.
List<Series> buildSeries(List<Game> all) {
  final map = <String, List<Game>>{};
  for (final g in all) {
    final k = _seriesKey(g.title);
    if (k.isEmpty) continue;
    map.putIfAbsent(k, () => []).add(g);
  }
  final out = <Series>[];
  map.forEach((k, list) {
    if (list.length < 2) return;
    list.sort((a, b) => (a.year ?? 0).compareTo(b.year ?? 0));
    final name = list.first.title
        .replaceAll(RegExp(r'[:\-–—].*$'), '')
        .replaceAll(
          RegExp(r'\s+(I{1,3}V?|VI{0,3}|IX|X|\d+)$', caseSensitive: false),
          '',
        )
        .trim();
    out.add(Series(k, name, list));
  });
  out.sort((a, b) => b.games.length.compareTo(a.games.length));
  return out;
}
