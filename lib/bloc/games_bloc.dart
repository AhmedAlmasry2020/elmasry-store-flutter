// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/bloc/games_bloc.dart - loads the catalog and handles search + filters.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/game.dart';
import '../services/games_api.dart';

// ---------------- Events ----------------

abstract class GamesEvent {}

/// Load (or reload) the catalog from the API.
class GamesRequested extends GamesEvent {}

class GamesQueryChanged extends GamesEvent {
  final String query;
  GamesQueryChanged(this.query);
}

/// Empty genre means "All".
class GamesGenreChanged extends GamesEvent {
  final String genre;
  GamesGenreChanged(this.genre);
}

// ---------------- State ----------------

class GamesState {
  final bool loading;
  final String? error;
  final List<Game> all;
  final String query;
  final String genre;

  const GamesState({
    required this.loading,
    required this.error,
    required this.all,
    required this.query,
    required this.genre,
  });

  const GamesState.initial()
      : loading = true,
        error = null,
        all = const [],
        query = '',
        genre = '';

  /// The games after the current search text and genre filter.
  List<Game> get visible {
    final q = query.trim().toLowerCase();
    return all.where((g) {
      final matchesQuery = q.isEmpty || g.title.toLowerCase().contains(q);
      final matchesGenre = genre.isEmpty || g.genre == genre;
      return matchesQuery && matchesGenre;
    }).toList();
  }

  /// All genres present in the catalog, sorted, for the filter chips.
  List<String> get genres {
    final set = <String>{};
    for (final g in all) {
      if (g.genre.isNotEmpty) set.add(g.genre);
    }
    return set.toList()..sort();
  }
}

// ---------------- Bloc ----------------

class GamesBloc extends Bloc<GamesEvent, GamesState> {
  final GamesApi api;

  GamesBloc(this.api) : super(const GamesState.initial()) {
    on<GamesRequested>(_onRequested);
    on<GamesQueryChanged>(
      (event, emit) => emit(GamesState(
        loading: state.loading,
        error: state.error,
        all: state.all,
        query: event.query,
        genre: state.genre,
      )),
    );
    on<GamesGenreChanged>(
      (event, emit) => emit(GamesState(
        loading: state.loading,
        error: state.error,
        all: state.all,
        query: state.query,
        genre: event.genre,
      )),
    );
  }

  Future<void> _onRequested(
      GamesRequested event, Emitter<GamesState> emit) async {
    emit(GamesState(
      loading: true,
      error: null,
      all: state.all,
      query: state.query,
      genre: state.genre,
    ));
    try {
      final games = await api.fetchGames();
      emit(GamesState(
        loading: false,
        error: null,
        all: games,
        query: state.query,
        genre: state.genre,
      ));
    } catch (_) {
      emit(GamesState(
        loading: false,
        error: 'Could not load the games. Check your internet and try again.',
        all: state.all,
        query: state.query,
        genre: state.genre,
      ));
    }
  }
}
