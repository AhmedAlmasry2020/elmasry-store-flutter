// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/bloc/favorites_cubit.dart - the user's favorite games, stored locally.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/game.dart';
import '../services/local_store.dart';

class FavoritesState {
  final List<Game> games;
  const FavoritesState(this.games);

  bool contains(String id) => games.any((g) => g.id == id);
}

class FavoritesCubit extends Cubit<FavoritesState> {
  final LocalStore store;
  String _userKey = 'guest';

  FavoritesCubit(this.store) : super(const FavoritesState([])) {
    loadFor(store.sessionEmail ?? 'guest');
  }

  /// Load the favorites of the current user (called on login/logout).
  void loadFor(String email) {
    _userKey = email;
    emit(FavoritesState(store.favoritesFor(email)));
  }

  Future<void> toggle(Game game) async {
    final list = List<Game>.from(state.games);
    final index = list.indexWhere((g) => g.id == game.id);
    if (index >= 0) {
      list.removeAt(index);
    } else {
      list.insert(0, game);
    }
    await store.saveFavorites(_userKey, list);
    emit(FavoritesState(list));
  }
}
