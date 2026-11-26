// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/details_screen.dart - game page: wallpaper, trailer, price, reserve, screenshots.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bloc/auth_cubit.dart';
import '../bloc/favorites_cubit.dart';
import '../bloc/reservations_cubit.dart';
import '../models/game.dart';
import '../theme.dart';
import '../widgets/net_image.dart';
import '../widgets/trailer_player.dart';

class DetailsScreen extends StatelessWidget {
  final Game game;

  const DetailsScreen({super.key, required this.game});

  Widget _chip(String text, {bool dim = false, bool gold = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: gold ? AppTheme.gold.withValues(alpha: 0.15) : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: gold ? AppTheme.gold : Colors.white12, width: 1),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 12,
                color: dim ? Colors.grey.shade400 : Colors.white)),
      );

  @override
  Widget build(BuildContext context) {
    final src = switch (game.ratingSource) {
      'metacritic' => ' Metacritic',
      'steam-reviews' => ' Steam reviews',
      _ => '',
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(game.title, overflow: TextOverflow.ellipsis),
        actions: [
          BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, favs) {
              final isFav = favs.contains(game.id);
              return IconButton(
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.redAccent : null),
                onPressed: () => context.read<FavoritesCubit>().toggle(game),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: NetImage(
                  game.wallpaper.isNotEmpty ? game.wallpaper : game.poster,
                  fallbackUrl: game.poster),
            ),
          ),
          const SizedBox(height: 16),
          Text(game.title,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold)),
          if (game.tagline.isNotEmpty &&
              !game.description.startsWith(
                  game.tagline.substring(0, game.tagline.length.clamp(0, 30))))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(game.tagline,
                  style: TextStyle(color: Colors.grey.shade400)),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(game.genre, gold: true),
              _chip(game.rating != null
                  ? '★ ${game.rating!.toStringAsFixed(1)}$src'
                  : '★ -'),
              if (game.year != null) _chip('${game.year}'),
              for (final p in game.platforms) _chip(p, dim: true),
            ],
          ),
          const SizedBox(height: 16),
          Text(game.description, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 16),
          if (game.hasTrailer) TrailerPlayer(game: game),
          const SizedBox(height: 16),
          _ReserveBar(game: game),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: game.store.isEmpty
                ? null
                : () => launchUrl(Uri.parse(game.store),
                    mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(game.isFree ? 'Install free on Steam' : 'Get it on Steam'),
          ),
          if (game.screenshots.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Screenshots',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: game.screenshots.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final thumb =
                      i < game.thumbs.length ? game.thumbs[i] : game.screenshots[i];
                  return GestureDetector(
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        backgroundColor: Colors.black,
                        insetPadding: const EdgeInsets.all(12),
                        child: InteractiveViewer(
                          child: NetImage(game.screenshots[i],
                              fit: BoxFit.contain),
                        ),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AspectRatio(
                          aspectRatio: 16 / 9, child: NetImage(thumb)),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              'Real Steam prices and ratings (snapshot 2026-11-24), shown in '
              'Egyptian pounds at 54.33 EGP per USD. Demo reservation: no '
              'payment and no game files. The Steam button is the official page.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReserveBar extends StatelessWidget {
  final Game game;
  const _ReserveBar({required this.game});

  @override
  Widget build(BuildContext context) {
    final reserved = context.watch<ReservationsCubit>().state.contains(game.id);
    final signedIn = context.watch<AuthCubit>().state.email != null;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(game.priceLabel,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                if (game.wasLabel != null)
                  Text('${game.wasLabel}  -${game.discount}%',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade300,
                          decoration: TextDecoration.lineThrough)),
              ],
            ),
          ),
          reserved
              ? OutlinedButton(
                  onPressed: () =>
                      context.read<ReservationsCubit>().toggle(game.id),
                  child: const Text('Reserved - cancel'),
                )
              : FilledButton(
                  onPressed: signedIn
                      ? () => context.read<ReservationsCubit>().toggle(game.id)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.gold,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(
                      game.comingSoon ? 'Pre-order (demo)' : 'Reserve this game'),
                ),
        ],
      ),
    );
  }
}
