// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/services/games_api.dart - loads the store catalog.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/game.dart';

/// The catalog is the same real Steam snapshot the React store uses
/// (posters, wallpapers, screenshots, trailers, prices, ratings), bundled as
/// an asset so it loads instantly and works offline. Images and trailers are
/// loaded from Steam's CDN, which allows cross-origin use in the browser.
class GamesApi {
  GamesApi();

  Future<List<Game>> fetchGames() async {
    final raw = await rootBundle.loadString('assets/games.json');
    final list = jsonDecode(raw) as List;
    return list.whereType<Map<String, dynamic>>().map(Game.fromJson).toList();
  }

  /// The Nostalgia list: 743 classics from 1965 to 2012 (Wikidata snapshot).
  Future<List<Classic>> fetchClassics() async {
    final raw = await rootBundle.loadString('assets/nostalgia.json');
    final list = jsonDecode(raw) as List;
    return list
        .whereType<Map<String, dynamic>>()
        .map(Classic.fromJson)
        .toList();
  }
}
