// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/favorites_screen.dart - the user's favorite games.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/favorites_cubit.dart';
import '../widgets/game_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        if (state.games.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 56,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(height: 12),
                Text(
                  'No favorites yet.\nTap the heart on any game.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade400),
                ),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.66,
          ),
          itemCount: state.games.length,
          itemBuilder: (context, index) => GameCard(game: state.games[index]),
        );
      },
    );
  }
}
