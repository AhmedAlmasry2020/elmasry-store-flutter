// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/models/game.dart - the Game and GameDetail data models.

/// One game in the catalog list.
class Game {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String gameUrl;

  const Game({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.gameUrl,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
      genre: json['genre'] as String? ?? '',
      platform: json['platform'] as String? ?? '',
      publisher: json['publisher'] as String? ?? '',
      developer: json['developer'] as String? ?? '',
      releaseDate: json['release_date'] as String? ?? '',
      gameUrl: json['game_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'thumbnail': thumbnail,
        'short_description': shortDescription,
        'genre': genre,
        'platform': platform,
        'publisher': publisher,
        'developer': developer,
        'release_date': releaseDate,
        'game_url': gameUrl,
      };
}

/// Full details of one game, loaded when the user opens it.
class GameDetail {
  final Game game;
  final String description;
  final String status;
  final List<String> screenshots;

  const GameDetail({
    required this.game,
    required this.description,
    required this.status,
    required this.screenshots,
  });

  factory GameDetail.fromJson(Map<String, dynamic> json) {
    final shots = <String>[];
    if (json['screenshots'] is List) {
      for (final s in json['screenshots'] as List) {
        if (s is Map && s['image'] is String) shots.add(s['image'] as String);
      }
    }
    return GameDetail(
      game: Game.fromJson(json),
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? '',
      screenshots: shots,
    );
  }
}
