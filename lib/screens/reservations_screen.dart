// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/screens/reservations_screen.dart - the user's reserved games (demo).
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/games_bloc.dart';
import '../bloc/reservations_cubit.dart';
import '../models/game.dart';
import '../widgets/game_card.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<ReservationsCubit>().state;
    final all = context.watch<GamesBloc>().state.all;
    final games = <Game>[
      for (final id in ids)
        for (final g in all)
          if (g.id == id) g
    ];
    if (games.isEmpty) {
      return Center(
        child: Text(
          'No reservations yet.\nOpen a game and tap "Reserve this game".',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade400),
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
      itemCount: games.length,
      itemBuilder: (context, i) => GameCard(game: games[i]),
    );
  }
}
