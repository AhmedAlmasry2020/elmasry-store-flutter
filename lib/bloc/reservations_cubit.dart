// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/bloc/reservations_cubit.dart - demo reservations and library (no payment), stored locally.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/local_store.dart';

/// A list of game ids kept per user on the device.
class IdListCubit extends Cubit<List<String>> {
  final LocalStore store;
  final String kind;
  String _userKey = 'guest';

  IdListCubit(this.store, this.kind) : super(const []) {
    loadFor(store.sessionEmail ?? 'guest');
  }

  void loadFor(String email) {
    _userKey = email;
    emit(store.idsFor(kind, email));
  }

  Future<void> add(String id) async {
    if (state.contains(id)) return;
    final list = [id, ...state];
    await store.saveIds(kind, _userKey, list);
    emit(list);
  }

  Future<void> remove(String id) async {
    final list = List<String>.from(state)..remove(id);
    await store.saveIds(kind, _userKey, list);
    emit(list);
  }

  Future<void> toggle(String id) => state.contains(id) ? remove(id) : add(id);
}

/// Demo reservations ("Reserve this game"): no payment, no game files.
class ReservationsCubit extends IdListCubit {
  ReservationsCubit(LocalStore store) : super(store, 'reservations');
}

/// "My Library": games marked as owned or finished a demo download.
class LibraryCubit extends IdListCubit {
  LibraryCubit(LocalStore store) : super(store, 'library');
}
