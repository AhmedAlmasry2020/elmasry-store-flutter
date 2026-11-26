// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/bloc/reservations_cubit.dart - demo reservations (no payment), stored locally.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/local_store.dart';

/// Ids (Steam appids) of the games the user reserved. Demo only: no payment,
/// no game files, same as the React store.
class ReservationsCubit extends Cubit<List<int>> {
  final LocalStore store;
  String _userKey = 'guest';

  ReservationsCubit(this.store) : super(const []) {
    loadFor(store.sessionEmail ?? 'guest');
  }

  void loadFor(String email) {
    _userKey = email;
    emit(store.reservationsFor(email));
  }

  Future<void> toggle(int id) async {
    final list = List<int>.from(state);
    list.contains(id) ? list.remove(id) : list.insert(0, id);
    await store.saveReservations(_userKey, list);
    emit(list);
  }
}
