// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/series_screen.dart - Trilogies: series and collections.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/games_bloc.dart';
import '../models/game.dart';
import '../theme.dart';
import '../utils/search.dart';
import '../widgets/net_image.dart';
import 'details_screen.dart';

class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key});

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  String _query = '';
  Series? _open;
  List<Series>? _series;
  int _seriesFor = -1;

  void _open_(Game g) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => DetailsScreen(game: g)));

  @override
  Widget build(BuildContext context) {
    final all = context.watch<GamesBloc>().state.all;
    if (_seriesFor != all.length) {
      _series = buildSeries(all);
      _seriesFor = all.length;
    }
    final series = _series ?? const <Series>[];
    final open = _open;
    if (open != null) {
      final games = [...open.games]
        ..sort((a, b) => (a.year ?? 0).compareTo(b.year ?? 0));
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _open = null),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('All series'),
            ),
          ),
          Text(
            open.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 8),
          for (final g in games)
            Card(
              color: AppTheme.surface,
              child: ListTile(
                leading: SizedBox(
                  width: 72,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: NetImage(
                      g.posterSmall.isNotEmpty ? g.posterSmall : g.poster,
                      fallbackUrl: g.poster,
                      fallbackColors: g.hues,
                    ),
                  ),
                ),
                title: Text(
                  g.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${g.year ?? "TBA"} · ${g.rating != null ? "★ ${g.rating!.toStringAsFixed(1)}" : "no rating"} · ${g.price == null ? (g.releaseDate.isEmpty ? "Coming soon" : g.releaseDate) : g.priceLabel}',
                ),
                trailing: FilledButton(
                  onPressed: () => _open_(g),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.gold,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              "Reserve, Steam and demo-download buttons live on each game's page - press Open.",
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ),
        ],
      );
    }
    final q = _query.trim().toLowerCase();
    final shown = series
        .where(
          (d) =>
              q.isEmpty ||
              d.name.toLowerCase().contains(q) ||
              d.games.any((p) => p.title.toLowerCase().contains(q)),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Games Trilogy',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold,
                ),
              ),
              Text(
                '${series.length} series and collections - every part of each saga in one place.',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search series...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.0,
            ),
            itemCount: shown.length,
            itemBuilder: (context, i) {
              final d = shown[i];
              final g = d.games.first;
              return GestureDetector(
                onTap: () => setState(() => _open = d),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: NetImage(
                            g.posterSmall.isNotEmpty ? g.posterSmall : g.poster,
                            fallbackUrl: g.poster,
                            fallbackColors: g.hues,
                            fallbackTitle: g.title,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${d.games.length} parts',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.gold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
