// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/widgets/game_card.dart - one game card in the grid.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/favorites_cubit.dart';
import '../bloc/reservations_cubit.dart';
import '../models/game.dart';
import '../screens/details_screen.dart';
import '../theme.dart';
import 'net_image.dart';

class GameCard extends StatelessWidget {
  final Game game;

  const GameCard({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => DetailsScreen(game: game))),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(
                    game.posterSmall.isNotEmpty
                        ? game.posterSmall
                        : game.poster,
                    fallbackUrl: game.poster,
                    fallbackColors: game.hues,
                    fallbackTitle: game.title,
                  ),
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Builder(
                      builder: (context) {
                        final owned = context
                            .watch<LibraryCubit>()
                            .state
                            .contains(game.id);
                        final reserved = context
                            .watch<ReservationsCubit>()
                            .state
                            .contains(game.id);
                        if (!owned && !reserved) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: owned
                                ? Colors.green.shade700
                                : AppTheme.gold,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            owned ? 'IN LIBRARY' : 'RESERVED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: owned ? Colors.white : Colors.black,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: BlocBuilder<FavoritesCubit, FavoritesState>(
                      builder: (context, favs) {
                        final isFav = favs.contains(game.id);
                        return GestureDetector(
                          onTap: () =>
                              context.read<FavoritesCubit>().toggle(game),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              size: 18,
                              color: isFav ? Colors.redAccent : Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          game.genre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.gold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (game.rating != null) ...[
                        const Icon(Icons.star, size: 13, color: AppTheme.gold),
                        const SizedBox(width: 2),
                        Text(
                          game.rating!.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          game.priceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ),
                      if (game.discount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '-${game.discount}%',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
