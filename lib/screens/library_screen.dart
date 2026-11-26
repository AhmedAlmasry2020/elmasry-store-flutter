// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/library_screen.dart - My Library + My Reservations lists.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bloc/auth_cubit.dart';
import '../bloc/games_bloc.dart';
import '../bloc/reservations_cubit.dart';
import '../models/game.dart';
import '../theme.dart';
import 'details_screen.dart';

class _Row {
  final String id;
  final String title;
  final String genre;
  final List<Color> hues;
  final String store;
  final Game? game;
  _Row(this.id, this.title, this.genre, this.hues, this.store, this.game);
}

Widget _swatch(_Row r) => Container(
  width: 44,
  height: 44,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(10),
    gradient: LinearGradient(colors: r.hues),
  ),
  child: Text(
    r.title.isEmpty ? '?' : r.title[0],
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
  ),
);

/// My Library · مكتبتي
class LibraryScreen extends StatelessWidget {
  final VoidCallback onBrowse;
  const LibraryScreen({super.key, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<LibraryCubit>().state;
    final state = context.watch<GamesBloc>().state;
    final rows = <_Row>[];
    for (final id in ids) {
      final g = state.all.where((x) => x.id == id).firstOrNull;
      if (g != null) {
        rows.add(_Row(id, g.title, g.genre, g.hues, g.store, g));
        continue;
      }
      if (id.startsWith('nostalgia-')) {
        final c = state.classics
            .where((x) => 'nostalgia-${x.id}' == id)
            .firstOrNull;
        if (c != null) {
          rows.add(
            _Row(
              id,
              c.title,
              'Classic',
              const [Color(0xFF7A5C2E), Color(0xFF2B2118)],
              c.wiki,
              null,
            ),
          );
        }
      }
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'My Library · مكتبتي',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.gold,
          ),
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Nothing here yet. Mark a game as "I own it" or finish a demo download and it lands here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade400),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: onBrowse,
                  child: const Text('Browse games'),
                ),
              ],
            ),
          ),
        for (final r in rows)
          Card(
            color: AppTheme.surface,
            child: ListTile(
              leading: _swatch(r),
              title: Text(
                r.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text('${r.genre} · in your library'),
              onTap: r.game == null
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailsScreen(game: r.game!),
                      ),
                    ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (r.store.isNotEmpty)
                    IconButton(
                      tooltip: 'Open store page',
                      icon: const Icon(Icons.open_in_new, size: 18),
                      onPressed: () => launchUrl(
                        Uri.parse(r.store),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  TextButton(
                    onPressed: () => context.read<LibraryCubit>().remove(r.id),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// My Reservations · الألعاب المحجوزة
class ReservationsScreen extends StatelessWidget {
  final VoidCallback onBrowse;
  const ReservationsScreen({super.key, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<ReservationsCubit>().state;
    final all = context.watch<GamesBloc>().state.all;
    final email = context.watch<AuthCubit>().state.email;
    final games = <Game>[
      for (final id in ids)
        for (final g in all)
          if (g.id == id) g,
    ];
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'My Reservations · الألعاب المحجوزة',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.gold,
          ),
        ),
        const SizedBox(height: 8),
        if (email == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Sign in to see and manage your reserved games.',
              textAlign: TextAlign.center,
            ),
          ),
        if (email != null && games.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Nothing reserved yet. The vault is waiting.',
                  style: TextStyle(color: Colors.grey.shade400),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: onBrowse,
                  child: const Text('Browse games'),
                ),
              ],
            ),
          ),
        for (final g in games)
          Card(
            color: AppTheme.surface,
            child: ListTile(
              leading: _swatch(
                _Row(g.id, g.title, g.genre, g.hues, g.store, g),
              ),
              title: Text(
                g.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text('${g.genre} · ${g.priceLabel} · reserved'),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => DetailsScreen(game: g))),
              trailing: TextButton(
                onPressed: () => context.read<ReservationsCubit>().remove(g.id),
                child: const Text('Cancel'),
              ),
            ),
          ),
      ],
    );
  }
}
