// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/advisor_screen.dart - offline game advisor chat with voice (Masry / Chloe).
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/games_bloc.dart';
import '../models/game.dart';
import '../services/speech.dart';
import '../theme.dart';
import 'details_screen.dart';

class _Msg {
  final String text;
  final bool mine;
  final List<Game> picks;
  _Msg(this.text, this.mine, [this.picks = const []]);
}

class _Reply {
  final String text;
  final List<Game> picks;
  _Reply(this.text, [this.picks = const []]);
}

class _Persona {
  final String nameAr, nameEn, advisorAr, availableAr;
  const _Persona(this.nameAr, this.nameEn, this.advisorAr, this.availableAr);
}

const _personas = {
  'masry': _Persona('مصري', 'Masry', 'مستشار الألعاب بتاعك', 'أنا موجود'),
  'chloe': _Persona('كلوي', 'Chloe', 'مستشارة الألعاب بتاعتك', 'أنا موجودة'),
};

const _presets = {
  'young': ('شاب', 1.2, 1.05),
  'normal': ('عادي', 1.0, 1.0),
  'deep': ('رخيم', 0.85, 0.95),
};

const _genreWords = {
  'Action': ['action', 'اكشن', 'أكشن'],
  'RPG': ['rpg', 'role', 'ار بي جي'],
  'Racing': ['race', 'racing', 'car', 'cars', 'سباق', 'عربيات'],
  'Sports': [
    'sport',
    'football',
    'soccer',
    'fc',
    'كورة',
    'كرة',
    'رياضة',
    'فيفا',
  ],
  'Horror': ['horror', 'scary', 'رعب', 'مخيف'],
  'Strategy': ['strategy', 'tactics', 'استراتيجية', 'استراتيجي'],
  'Shooter': ['shooter', 'fps', 'shoot', 'gun', 'تصويب', 'حرب', 'ضرب نار'],
  'Adventure': ['adventure', 'مغامرة', 'مغامرات'],
  'Sandbox': ['sandbox', 'build', 'craft', 'minecraft', 'ماينكرافت', 'بناء'],
  'Fighting': ['fighting', 'fight', 'tekken', 'قتال', 'مصارعة'],
  'Simulation': ['simulation', 'محاكاة', 'محاكي'],
  'Indie': ['indie', 'مستقلة'],
  'Software': [
    'software',
    'برنامج',
    'برامج',
    'اداة',
    'أداة',
    'تطبيق',
    'تطبيقات',
  ],
};

String _pt(Game g) => g.priceLabel;
String _kc(Game g) =>
    '${g.title} (${g.isFree
        ? "بلاش - free"
        : g.price == null
        ? "شوف السعر على المتجر الرسمي"
        : _pt(g)}, تقييم ${g.rating ?? "؟"}/5)';
String _yc(Game g) =>
    '${g.title} (${g.isFree
        ? "free"
        : g.price == null
        ? "see the official store"
        : _pt(g)}, ${g.rating ?? "?"}/5)';

List<Game> _top(Iterable<Game> s, [int n = 3]) =>
    (s.where((t) => t.rating != null).toList()
          ..sort((a, b) => b.rating!.compareTo(a.rating!)))
        .take(n)
        .toList();

List<String> _titleKeys(String title) {
  final a = title.toLowerCase().replaceAll(RegExp(r'[™®©]'), '').trim();
  final t = a.split(RegExp(r'\s*[:\-–—]\s*')).first.trim();
  final e = t.replaceAll(RegExp(r'\s+\d+$'), '').trim();
  return {a, t, e}.where((i) => i.length >= 4).toList();
}

/// Rule-based answer logic, ported from the React store's offline advisor.
_Reply _answer(
  String raw,
  List<Game> catalog,
  Map<String, dynamic> mem,
  _Persona who,
) {
  var a = catalog;
  final lower = raw.toLowerCase();
  if (!RegExp(r'(software|wallpaper engine|برنامج|تطبيق|أداة)')
      .hasMatch(lower)) {
    a = a.where((f) => f.genre != 'Software').toList();
  }
  const ar = '٠١٢٣٤٥٦٧٨٩';
  final c = lower.split('').map((ch) {
    final i = ar.indexOf(ch);
    return i >= 0 ? '$i' : ch;
  }).join();
  final r = RegExp(r'[\u0600-\u06FF]').hasMatch(raw);
  final d = RegExp(
    r'(?:under|below|less than|<|max|أقل من|اقل من|بأقل من|باقل من|تحت|بـ)\s*\$?\s*(\d+)',
  ).firstMatch(c);
  String? p;
  for (final e in _genreWords.entries) {
    if (e.value.any(c.contains)) {
      p = e.key;
      break;
    }
  }
  if (p != null) mem['genre'] = p;
  if (d != null) mem['budget'] = int.parse(d.group(1)!);
  final memGenre = mem['genre'] as String?;

  if (p == null &&
      RegExp(r'(أرخص|ارخص|أغلى|cheaper|pricier|another|غيرها|تانية|غيره)')
          .hasMatch(c) &&
      memGenre != null) {
    var f = a
        .where((b) => b.genre == memGenre && !b.isFree && b.price != null)
        .toList();
    if (c.contains('cheaper') || c.contains('أرخص') || c.contains('ارخص')) {
      f.sort((b, l) => b.price!.compareTo(l.price!));
    } else {
      f.sort((b, l) => l.price!.compareTo(b.price!));
    }
    if (f.isNotEmpty) {
      return _Reply(
        r
            ? 'على ذوقك طبعاً 😌 في الـ$memGenre عندي لك ${_kc(f.first)}. خدها مني، دي حتة لعبة.'
            : 'In $memGenre, take a look at ${_yc(f.first)}. You will not regret it.',
        [f.first],
      );
    }
  }

  final o = a.where((t) => _titleKeys(t.title).any(c.contains)).toList();
  if (o.length >= 2 && RegExp(r'( vs | ولا | و لا | or )').hasMatch(c)) {
    final f = o[0], h = o[1];
    final b = (f.rating ?? 0) >= (h.rating ?? 0) ? f : h;
    return _Reply(
      r
          ? 'بص يا صاحبي, ${f.title} تقييمها ${f.rating ?? "؟"}/5 وسعرها ${f.price == null ? "شوف المتجر الرسمي" : _pt(f)}، و${h.title} تقييمها ${h.rating ?? "؟"}/5 وسعرها ${h.price == null ? "شوف المتجر الرسمي" : _pt(h)}. أنا مع ${b.title}، دي اللي تستاهل فلوسك فعلاً 😄'
          : '${f.title}: ${f.rating ?? "?"}/5 at ${f.price == null ? "see official store" : _pt(f)}. ${h.title}: ${h.rating ?? "?"}/5 at ${h.price == null ? "see official store" : _pt(h)}. My money goes on ${b.title}.',
      [f, h],
    );
  }
  if (o.length == 1) {
    final f = o.first;
    return _Reply(
      r
          ? '${f.title}؟ اختيار جامد 👌 ${f.genre} من سنة ${f.year ?? "؟"}، تقييمها ${f.rating ?? "؟"}/5 وسعرها ${f.isFree
                ? "بلاش"
                : f.price == null
                ? "شوف المتجر الرسمي"
                : _pt(f)}. افتحها من المتجر تشوف التريلر وتحجزها.'
          : '${f.title} - solid pick. ${f.genre}, ${f.year ?? "?"}, rated ${f.rating ?? "?"}/5 at ${f.isFree
                ? "free"
                : f.price == null
                ? "see official store"
                : _pt(f)}. Open it in the store for the trailer and reservation.',
      [f],
    );
  }
  if (c.contains('cheapest') || c.contains('ارخص') || c.contains('أرخص')) {
    final l = a.where((b) => !b.isFree && b.price != null).toList()
      ..sort((b, l) => b.price!.compareTo(l.price!));
    if (l.isNotEmpty) {
      return _Reply(
        r
            ? 'أرخص لعبة عندنا هي ${_kc(l.first)}. سعر زي الفول 🫘 عايز أحجزهالك؟'
            : 'The cheapest pick is ${_yc(l.first)}. Great value. Want it reserved?',
        [l.first],
      );
    }
  }
  if (c.contains('free') ||
      c.contains('بلاش') ||
      c.contains('مجانا') ||
      c.contains('مجانية')) {
    final f = a.where((h) => h.isFree).take(4).toList();
    return _Reply(
      r
          ? 'عندنا ألعاب بلاش يا باشا: ${f.map((h) => h.title).join("، ")}. حمل أي واحدة منهم من Steam على طول 😎'
          : 'Free to play picks: ${f.map((h) => h.title).join(", ")}. Install straight from Steam.',
      f,
    );
  }
  if (c.contains('best') ||
      c.contains('top') ||
      c.contains('احسن') ||
      c.contains('أحسن') ||
      c.contains('افضل') ||
      c.contains('أفضل')) {
    final f = p != null ? a.where((b) => b.genre == p).toList() : a;
    final h = _top(f);
    return _Reply(
      r
          ? 'أعلى تقييمات عندنا دلوقتي: ${h.map((b) => "${b.title} (${b.rating}/5)").join("، ")}. قولي نوع معين وأظبطلك اختيار على مزاجك 😉'
          : 'Top rated right now: ${h.map((b) => "${b.title} (${b.rating}/5)").join(", ")}. Name a genre and I will narrow it down.',
      h,
    );
  }
  if (p != null || d != null) {
    var f = a;
    final h = p ?? memGenre;
    final budget = d == null ? null : int.parse(d.group(1)!);
    if (h != null) {
      final l = f.where((x) => x.genre == h).toList();
      if (budget == null ||
          l.any((x) => x.price != null && Game.egp(x.price!) <= budget)) {
        f = l;
      }
    }
    if (budget != null) {
      f = f
          .where(
            (l) =>
                l.isFree || (l.price != null && Game.egp(l.price!) <= budget),
          )
          .toList();
    }
    if (f.isEmpty) {
      return _Reply(
        r
            ? 'مفيش حاجة بالمواصفات دي عندنا لسه.. جرب نوع تاني أو زود الميزانية شوية 😅'
            : 'Nothing matches that yet - try another genre or a higher budget.',
      );
    }
    final b = _top(f);
    return _Reply(
      r
          ? 'واللهي عندك ذوق 👏 شوف الترشيحات دي: ${b.map(_kc).join("، ")}. افتح أي واحدة منهم تشوف التريلر وتحجز.'
          : 'Good taste. Try: ${b.map(_yc).join(", ")}. Open any of them for the trailer and reservation.',
      b,
    );
  }
  if (RegExp(r'(hi|hello|hey|salam|ازيك|اهلا|أهلا|صباح|مساء)').hasMatch(c)) {
    return _Reply(
      r
          ? 'أهلاً بيك في المصرى ستور 👋 أنا ${who.nameAr}، ${who.advisorAr}. قولي عايز لعبة إيه: أكشن؟ رعب؟ كورة؟ ولا عندك ميزانية معينة؟'
          : 'Hey! I am ${who.nameEn}, your game advisor. Ask me things like "recommend a horror game", "best RPG", or "games under 1500 EGP".',
    );
  }
  if (c.contains('thank') || c.contains('شكرا') || c.contains('تسلم')) {
    return _Reply(
      r
          ? 'العفو يا معلم ❤ أي وقت عايز لعبة ${who.availableAr}'
          : 'Anytime! I am here whenever you need a game.',
    );
  }
  if (c.contains('نكتة') || c.contains('ضحكني') || c.contains('joke')) {
    return _Reply(
      r
          ? 'قالوا على اللاعب المصري بياخد اللعبة على أعلى صعوبة؟ لأنه متعود يعيش على الوضع الصعب أصلاً 😂 طيب جد، عايز لعبة إيه؟'
          : 'Why do Egyptian gamers play on the hardest difficulty? They are used to life on hard mode 😂 So - what game are we getting you?',
    );
  }
  if (memGenre != null) {
    return _Reply(
      r
          ? 'لسه فاكر إنك بتحب الـ$memGenre 😏 عايز ترشيحات منها ولا نغير النوع؟ ولو عندك ميزانية قولي.'
          : 'I remember you like $memGenre. Want picks from there, or switch genres? Give me a budget if you have one.',
    );
  }
  return _Reply(
    r
        ? 'مش فاهم قصدك بالظبط 😅 قولي نوع (أكشن، رعب، سباق، كورة...) أو ميزانية ("أقل من ١٥٠٠ EGP") وهجيبلك أحلى ترشيحات.'
        : 'Tell me a genre (action, RPG, racing, horror...) or a budget ("under 1500 EGP") and I will recommend games from the store catalog.',
  );
}

/// Offline advisor (the live React store also runs in offline mode: no AI key).
class AdvisorScreen extends StatefulWidget {
  const AdvisorScreen({super.key});

  @override
  State<AdvisorScreen> createState() => _AdvisorScreenState();
}

class _AdvisorScreenState extends State<AdvisorScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final Map<String, dynamic> _mem = {};
  String _persona = 'masry';
  String _preset = 'young';
  bool _muted = false;
  bool _settings = false;
  late final List<_Msg> _msgs = [_Msg(_hello(), false)];

  String _hello() {
    final w = _personas[_persona]!;
    return 'أهلاً بيك 👋 أنا ${w.nameAr}، ${w.advisorAr}. اسألني بالعربي أو بالإنجليزي، وأنا أرد عليك وأسمعك صوتي كمان.';
  }

  static const _suggestions = [
    'أحسن RPG؟',
    'ألعاب أقل من ١٥٠٠ EGP',
    'حاجة رعب',
    'Best racing game?',
  ];

  @override
  void dispose() {
    Speech.instance.stop();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _clean(String s) => s
      .replaceAll(
        RegExp(
          r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
          unicode: true,
        ),
        '',
      )
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .trim();

  void _send(List<Game> all, [String? preset]) {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    final reply = _answer(text, all, _mem, _personas[_persona]!);
    setState(() {
      _msgs.add(_Msg(text, true));
      _msgs.add(_Msg(reply.text, false, reply.picks));
      _controller.clear();
    });
    if (!_muted) {
      final pr = _presets[_preset]!;
      Speech.instance.speak(
        _clean(reply.text),
        arabic: RegExp(r'[\u0600-\u06FF]').hasMatch(reply.text),
        pitch: pr.$2,
        rate: pr.$3,
      );
    }
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<GamesBloc>().state.all;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              _persona == 'chloe' ? 'Chloe · كلوي' : 'Masry AI · مصري',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'Offline mode · وضع أوفلاين',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _muted ? 'Unmute voice' : 'Mute voice',
            icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
            onPressed: () {
              setState(() => _muted = !_muted);
              if (_muted) Speech.instance.stop();
            },
          ),
          IconButton(
            tooltip: 'Voice settings',
            icon: const Icon(Icons.tune),
            onPressed: () => setState(() => _settings = !_settings),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_settings)
            Container(
              color: AppTheme.surface,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إعدادات الصوت',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final e in _personas.entries)
                        ChoiceChip(
                          label: Text(e.value.nameAr),
                          selected: _persona == e.key,
                          onSelected: (_) => setState(() {
                            _persona = e.key;
                            if (_msgs.length == 1) {
                              _msgs[0] = _Msg(_hello(), false);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final e in _presets.entries)
                        ChoiceChip(
                          label: Text(e.value.$1),
                          selected: _preset == e.key,
                          onSelected: (_) => setState(() => _preset = e.key),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              itemCount: _msgs.length,
              itemBuilder: (context, i) {
                final m = _msgs[i];
                return Align(
                  alignment: m.mine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 420),
                    decoration: BoxDecoration(
                      color: m.mine ? AppTheme.gold : AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.text,
                          style: TextStyle(
                            color: m.mine ? Colors.black : Colors.white,
                          ),
                        ),
                        for (final g in m.picks)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => DetailsScreen(game: g),
                                ),
                              ),
                              child: Text(
                                '${g.title} · ${g.priceLabel}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final s in _suggestions)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(s),
                      onPressed: () => _send(all, s),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _send(all),
                    decoration: const InputDecoration(
                      hintText: 'اسأل عن أي لعبة...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _send(all),
                  icon: const Icon(Icons.send),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.gold,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
