// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/services/games_api.dart - talks to the FreeToGame API.
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/game.dart';

/// Thin client for the FreeToGame API (free, no API key needed).
/// Docs: https://www.freetogame.com/api-doc
class GamesApi {
  static const String _base = 'https://www.freetogame.com/api';

  final http.Client _client;

  GamesApi([http.Client? client]) : _client = client ?? http.Client();

  /// The full free-to-play games catalog.
  Future<List<Game>> fetchGames() async {
    final res = await _client
        .get(Uri.parse('$_base/games'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Games API error ${res.statusCode}');
    }
    final list = jsonDecode(res.body) as List;
    return list
        .whereType<Map<String, dynamic>>()
        .map(Game.fromJson)
        .toList();
  }

  /// Full details (description + screenshots) for one game.
  Future<GameDetail> fetchGameDetail(int id) async {
    final res = await _client
        .get(Uri.parse('$_base/game?id=$id'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Game details API error ${res.statusCode}');
    }
    return GameDetail.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}
