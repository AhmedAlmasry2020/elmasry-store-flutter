// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/advisor_screen.dart - offline game advisor chat (Masry).
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/games_bloc.dart';
import '../models/game.dart';
import '../theme.dart';
import 'details_screen.dart';

class _Msg {
  final String text;
  final bool mine;
  final List<Game> picks;
  _Msg(this.text, this.mine, [this.picks = const []]);
}

/// Rule-based advisor, same idea as the React store's offline advisor:
/// ask for a genre, a budget in EGP, "free", "cheapest" or "best".
class AdvisorScreen extends StatefulWidget {
  const AdvisorScreen({super.key});

  @override
  State<AdvisorScreen> createState() => _AdvisorScreenState();
}

class _AdvisorScreenState extends State<AdvisorScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [
    _Msg(
        'أنا مصري، مستشار الألعاب بتاعك 🎮 قولي نوع (أكشن، رعب، سباق...) أو ميزانية '
        '("أقل من 1500 EGP") وأرشحلك.',
        false),
  ];

  static const _genres = {
    'Action': ['action', 'اكشن', 'أكشن'],
    'RPG': ['rpg', 'ار بي جي'],
    'Horror': ['horror', 'رعب'],
    'Racing': ['racing', 'race', 'سباق', 'سيارات'],
    'Strategy': ['strategy', 'استراتيجي', 'استراتيجية'],
    'Shooter': ['shooter', 'fps', 'تصويب', 'شوتر'],
    'Sports': ['sports', 'football', 'كورة', 'رياضة'],
    'Adventure': ['adventure', 'مغامرة', 'مغامرات'],
    'Simulation': ['simulation', 'محاكاة'],
    'Fighting': ['fighting', 'قتال'],
    'Sandbox': ['sandbox', 'ساندبوكس'],
  };

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _norm(String s) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    return s.toLowerCase().split('').map((c) {
      final i = ar.indexOf(c);
      return i >= 0 ? '$i' : c;
    }).join();
  }

  _Msg _answer(String raw, List<Game> all) {
    final q = _norm(raw);
    final isAr = RegExp(r'[\u0600-\u06FF]').hasMatch(raw);
    String? genre;
    for (final e in _genres.entries) {
      if (e.value.any(q.contains)) genre = e.key;
    }
    final budget = RegExp(r'(\d{3,5})').firstMatch(q);
    final maxEgp = budget == null ? null : int.parse(budget.group(1)!);

    // A specific title?
    final byTitle = all
        .where((g) => g.title.length > 3 && q.contains(g.title.toLowerCase()))
        .toList();
    if (byTitle.isNotEmpty) {
      final g = byTitle.first;
      return _Msg(
          isAr
              ? '${g.title}؟ اختيار جامد 👌 ${g.genre}، تقييمها ${g.rating?.toStringAsFixed(1) ?? "؟"}/5 وسعرها ${g.priceLabel}. افتحها تشوف التريلر.'
              : '${g.title}: solid pick. ${g.genre}, rated ${g.rating?.toStringAsFixed(1) ?? "?"}/5 at ${g.priceLabel}. Open it for the trailer.',
          false,
          [g]);
    }

    var pool = all.where((g) => g.genre != 'Software').toList();
    if (q.contains('free') || q.contains('بلاش') || q.contains('مجان')) {
      pool = pool.where((g) => g.isFree).toList();
    }
    if (genre != null) pool = pool.where((g) => g.genre == genre).toList();
    if (maxEgp != null) {
      pool = pool
          .where((g) =>
              g.isFree || (g.price != null && g.price! * Game.egpRate <= maxEgp))
          .toList();
    }
    if (q.contains('cheap') || q.contains('ارخص') || q.contains('أرخص')) {
      pool = pool.where((g) => !g.isFree && g.price != null).toList()
        ..sort((a, b) => a.price!.compareTo(b.price!));
    } else {
      pool.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    }
    if (genre == null &&
        maxEgp == null &&
        !(q.contains('free') ||
            q.contains('بلاش') ||
            q.contains('cheap') ||
            q.contains('ارخص') ||
            q.contains('أرخص') ||
            q.contains('best') ||
            q.contains('افضل') ||
            q.contains('أفضل') ||
            q.contains('احسن') ||
            q.contains('أحسن'))) {
      return _Msg(
          isAr
              ? 'مش فاهم قصدك بالظبط 😅 قولي نوع (أكشن، رعب، سباق...) أو ميزانية وهجيبلك ترشيحات.'
              : 'Tell me a genre (action, RPG, racing, horror...) or a budget ("under 1500 EGP") and I will recommend games.',
          false);
    }
    final picks = pool.take(4).toList();
    if (picks.isEmpty) {
      return _Msg(
          isAr
              ? 'مفيش حاجة بالمواصفات دي عندنا لسه 😅 جرب نوع تاني أو زود الميزانية.'
              : 'Nothing matches that yet. Try another genre or a higher budget.',
          false);
    }
    return _Msg(
        isAr
            ? 'واللهي عندك ذوق 👏 شوف الترشيحات دي، افتح أي واحدة تشوف التريلر:'
            : 'Good taste. Here are my picks, open one to watch the trailer:',
        false,
        picks);
  }

  void _send(List<Game> all) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _msgs.add(_Msg(text, true));
      _msgs.add(_answer(text, all));
      _controller.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<GamesBloc>().state.all;
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(12),
            itemCount: _msgs.length,
            itemBuilder: (context, i) {
              final m = _msgs[i];
              return Align(
                alignment:
                    m.mine ? Alignment.centerRight : Alignment.centerLeft,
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
                      Text(m.text,
                          style: TextStyle(
                              color: m.mine ? Colors.black : Colors.white)),
                      for (final g in m.picks)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => DetailsScreen(game: g)),
                            ),
                            child: Text('${g.title} · ${g.priceLabel}',
                                overflow: TextOverflow.ellipsis),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _send(all),
                  decoration:
                      const InputDecoration(hintText: 'اسأل عن أي لعبة...'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _send(all),
                icon: const Icon(Icons.send),
                style: IconButton.styleFrom(
                    backgroundColor: AppTheme.gold,
                    foregroundColor: Colors.black),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
