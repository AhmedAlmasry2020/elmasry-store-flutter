// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/home_screen.dart - catalog grid with search and genre filters.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/games_bloc.dart';
import '../theme.dart';
import '../widgets/game_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GamesBloc, GamesState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                onChanged: (value) =>
                    context.read<GamesBloc>().add(GamesQueryChanged(value)),
                decoration: const InputDecoration(
                  hintText: 'Search games...',
                  prefixIcon: Icon(Icons.search),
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
                      onTap: () => context
                          .read<GamesBloc>()
                          .add(GamesGenreChanged('')),
                    ),
                    for (final genre in state.genres)
                      _GenreChip(
                        label: genre,
                        selected: state.genre == genre,
                        onTap: () => context
                            .read<GamesBloc>()
                            .add(GamesGenreChanged(genre)),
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

  Widget _buildBody(BuildContext context, GamesState state) {
    if (state.loading && state.all.isEmpty) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.gold));
    }
    if (state.error != null && state.all.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(state.error!, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () =>
                  context.read<GamesBloc>().add(GamesRequested()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    final games = state.visible;
    if (games.isEmpty) {
      return const Center(child: Text('No games match your search.'));
    }
    return RefreshIndicator(
      onRefresh: () async =>
          context.read<GamesBloc>().add(GamesRequested()),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: games.length,
        itemBuilder: (context, index) => GameCard(game: games[index]),
      ),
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
