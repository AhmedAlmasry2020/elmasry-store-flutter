// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/services/local_store.dart - local storage (session + favorites) with Hive.
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/game.dart';

/// Stores the login session and each user's favorites on the device.
///
/// - Box "session": one value, the logged-in email.
/// - Box "favorites": email -> JSON list of favorited games.
class LocalStore {
  static const String _sessionBox = 'session';
  static const String _favoritesBox = 'favorites';
  static const String _reservationsBox = 'reservations';
  static const String _libraryBox = 'library';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_sessionBox);
    await Hive.openBox<String>(_favoritesBox);
    await Hive.openBox<String>(_reservationsBox);
    await Hive.openBox<String>(_libraryBox);
  }

  // ----- Session -----

  String? get sessionEmail => Hive.box(_sessionBox).get('email') as String?;

  Future<void> saveSession(String email) =>
      Hive.box(_sessionBox).put('email', email);

  Future<void> clearSession() => Hive.box(_sessionBox).delete('email');

  // ----- Favorites -----

  List<Game> favoritesFor(String email) {
    final raw = Hive.box<String>(_favoritesBox).get(email);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.whereType<Map<String, dynamic>>().map(Game.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFavorites(String email, List<Game> games) {
    final raw = jsonEncode(games.map((g) => g.toJson()).toList());
    return Hive.box<String>(_favoritesBox).put(email, raw);
  }

  // ----- Reservations + library (lists of game ids) -----

  List<String> idsFor(String kind, String email) {
    final box = Hive.box<String>(
      kind == 'library' ? _libraryBox : _reservationsBox,
    );
    final raw = box.get(email);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => e is int ? 'app-$e' : '$e')
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveIds(String kind, String email, List<String> ids) =>
      Hive.box<String>(kind == 'library' ? _libraryBox : _reservationsBox)
          .put(email, jsonEncode(ids));
}
