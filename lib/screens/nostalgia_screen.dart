// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/nostalgia_screen.dart - 743 classics from 1965 to 2012 (Wikidata snapshot).
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bloc/games_bloc.dart';
import '../bloc/reservations_cubit.dart';
import '../models/game.dart';
import '../theme.dart';
import '../widgets/net_image.dart';

class NostalgiaScreen extends StatefulWidget {
  const NostalgiaScreen({super.key});

  @override
  State<NostalgiaScreen> createState() => _NostalgiaScreenState();
}

class _NostalgiaScreenState extends State<NostalgiaScreen> {
  static const int _page = 24;
  String _query = '';
  String _decade = 'All';
  String _platform = 'All';
  int _limit = _page;
  String? _downloading;

  Color _tint(String title) {
    var a = 0;
    for (final c in title.codeUnits) {
      a = (a * 31 + c) & 0xFFFFFFFF;
    }
    return HSLColor.fromAHSL(1, (a % 360).toDouble(), 0.55, 0.35).toColor();
  }

  void _download(Classic c) {
    setState(() => _downloading = c.id);
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      context.read<LibraryCubit>().add('nostalgia-${c.id}');
      setState(() => _downloading = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final classics = context.watch<GamesBloc>().state.classics;
    final owned = context.watch<LibraryCubit>().state;
    final decades = <String>{
      for (final c in classics) '${(c.year ~/ 10) * 10}s',
    }.toList();
    final platforms = <String>{
      for (final c in classics) ...c.platforms,
    }.toList()..sort();
    final q = _query.trim().toLowerCase();
    final list = classics
        .where(
          (c) =>
              (_decade == 'All' || '${(c.year ~/ 10) * 10}s' == _decade) &&
              (_platform == 'All' || c.platforms.contains(_platform)) &&
              (q.isEmpty || c.title.toLowerCase().contains(q)),
        )
        .toList();
    final shown = list.take(_limit).toList();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nostalgia',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.gold,
                  ),
                ),
                Text(
                  '${classics.length} classics from 1965 to 2012 (Wikidata, snapshot 2026-11-24). ${classics.where((c) => c.image != null).length} have cover art from Wikimedia Commons; the rest show generated placeholders.',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (v) => setState(() {
                    _query = v;
                    _limit = _page;
                  }),
                  decoration: const InputDecoration(
                    hintText: 'Search classics...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final d in ['All', ...decades])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(d),
                            selected: _decade == d,
                            selectedColor: AppTheme.gold,
                            labelStyle: TextStyle(
                              color: _decade == d ? Colors.black : Colors.white,
                            ),
                            onSelected: (_) => setState(() {
                              _decade = d;
                              _limit = _page;
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
                DropdownButton<String>(
                  value: _platform,
                  isExpanded: true,
                  items: [
                    for (final p in ['All', ...platforms])
                      DropdownMenuItem(
                        value: p,
                        child: Text(
                          p == 'All' ? 'All platforms' : p,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _platform = v ?? 'All';
                    _limit = _page;
                  }),
                ),
              ],
            ),
          ),
        ),
        if (list.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('No classics match those filters.')),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.7,
              ),
              delegate: SliverChildBuilderDelegate((context, i) {
                final c = shown[i];
                final isOwned = owned.contains('nostalgia-${c.id}');
                return Container(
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
                            c.image ?? '',
                            fallbackColors: [
                              _tint(c.title),
                              _tint('${c.title}x').withValues(alpha: 0.5),
                            ],
                            fallbackTitle: c.title,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${c.year} · ${c.platforms.take(2).join(" · ")}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.gold,
                              ),
                            ),
                            Text(
                              c.series ??
                                  (c.genres.isEmpty ? '' : c.genres.first),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                        child: Row(
                          children: [
                            TextButton(
                              onPressed: () => launchUrl(
                                Uri.parse(c.wiki),
                                mode: LaunchMode.externalApplication,
                              ),
                              child: const Text(
                                'Reference',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Download (demo)',
                              visualDensity: VisualDensity.compact,
                              onPressed: _downloading == c.id || isOwned
                                  ? null
                                  : () => _download(c),
                              icon: Icon(
                                isOwned
                                    ? Icons.check_circle
                                    : _downloading == c.id
                                    ? Icons.hourglass_top
                                    : Icons.download,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }, childCount: shown.length),
            ),
          ),
        if (shown.length < list.length)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Center(
                child: OutlinedButton(
                  onPressed: () => setState(() => _limit += _page),
                  child: Text('Show more (${list.length - shown.length} left)'),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
