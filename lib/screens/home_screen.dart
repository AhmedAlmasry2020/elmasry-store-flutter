// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/home_screen.dart - catalog grid with search and genre filters.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/games_bloc.dart';
import '../models/game.dart';
import '../theme.dart';
import '../widgets/game_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _page = 24;
  int _limit = _page;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GamesBloc, GamesState>(
      listenWhen: (a, b) => a.query != b.query || a.genre != b.genre,
      listener: (_, _) => setState(() => _limit = _page),
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                onChanged: (value) =>
                    context.read<GamesBloc>().add(GamesQueryChanged(value)),
                decoration: InputDecoration(
                  hintText: 'Search ${state.all.length} games...',
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            if (state.genres.isNotEmpty)
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _GenreChip(
                      label: 'All',
                      selected: state.genre.isEmpty,
                      onTap: () =>
                          context.read<GamesBloc>().add(GamesGenreChanged('')),
                    ),
                    for (final genre in state.genres)
                      _GenreChip(
                        label: genre,
                        selected: state.genre == genre,
                        onTap: () => context.read<GamesBloc>().add(
                          GamesGenreChanged(genre),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(child: _buildBody(context, state)),
          ],
        );
      },
    );
  }

  SliverToBoxAdapter _heading(String text) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.gold,
        ),
      ),
    ),
  );

  SliverPadding _grid(List<Game> games) => SliverPadding(
    padding: const EdgeInsets.all(12),
    sliver: SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.66,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, i) => GameCard(game: games[i]),
        childCount: games.length,
      ),
    ),
  );

  Widget _buildBody(BuildContext context, GamesState state) {
    if (state.loading && state.all.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.gold),
      );
    }
    if (state.error != null && state.all.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(state.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<GamesBloc>().add(GamesRequested()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    final games = state.visible;
    if (games.isEmpty) {
      return const Center(
        child: Text('No games match that search. Try another title or genre.'),
      );
    }
    final plain = state.genre.isEmpty && state.query.trim().isEmpty;
    final shown = games.take(_limit).toList();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final newGames = state.all.where((g) {
      if (g.comingSoon || (g.rating == null && (g.reviewCount ?? 0) < 150)) {
        return false;
      }
      return g.releaseMs != null
          ? nowMs - g.releaseMs! < 400 * 24 * 3600 * 1000
          : (g.year != null && g.year! >= 2025);
    }).toList()..sort((a, b) => (b.releaseMs ?? 0).compareTo(a.releaseMs ?? 0));
    final soon = state.all.where((g) => g.comingSoon).toList()
      ..sort(
        (a, b) => (a.releaseMs ?? 1 << 60).compareTo(b.releaseMs ?? 1 << 60),
      );
    return CustomScrollView(
      slivers: [
        if (plain && newGames.isNotEmpty) ...[
          _heading('New releases'),
          _grid(newGames.take(12).toList()),
        ],
        if (plain && soon.isNotEmpty) ...[
          _heading('Coming soon'),
          _grid(soon.take(8).toList()),
        ],
        if (plain) _heading('All games'),
        _grid(shown),
        if (shown.length < games.length)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Center(
                child: OutlinedButton(
                  onPressed: () => setState(() => _limit += _page),
                  child: Text(
                    'Show more (${games.length - shown.length} left)',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenreChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppTheme.gold,
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
