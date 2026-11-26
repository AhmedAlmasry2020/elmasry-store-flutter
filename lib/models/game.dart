// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/models/game.dart - the Game model (same catalog as the React store).

/// One game of the store catalog (real Steam data snapshot, see assets/games.json).
class Game {
  final int id; // Steam appid
  final String title;
  final String genre;
  final List<String> platforms;
  final String tagline;
  final String description;
  final double? price; // USD, null = unknown / coming soon
  final bool isFree;
  final int discount;
  final double? basePrice;
  final double? rating; // out of 5
  final String? ratingSource;
  final int? year;
  final String poster;
  final String wallpaper;
  final String trailer; // HLS (.m3u8) url or ''
  final String trailerYouTube; // YouTube id or ''
  final String store;
  final List<String> screenshots;
  final List<String> thumbs;
  final String releaseDate;
  final bool comingSoon;
  final bool isNew;
  final int? releaseMs;

  const Game({
    required this.id,
    required this.title,
    required this.genre,
    required this.platforms,
    required this.tagline,
    required this.description,
    required this.price,
    required this.isFree,
    required this.discount,
    required this.basePrice,
    required this.rating,
    required this.ratingSource,
    required this.year,
    required this.poster,
    required this.wallpaper,
    required this.trailer,
    required this.trailerYouTube,
    required this.store,
    required this.screenshots,
    required this.thumbs,
    required this.releaseDate,
    required this.comingSoon,
    required this.isNew,
    required this.releaseMs,
  });

  /// Back-compat for widgets that use the card image.
  String get thumbnail => poster;

  bool get hasTrailer => trailer.isNotEmpty || trailerYouTube.isNotEmpty;

  /// Price in Egyptian pounds (same rate as the React store: 54.33 EGP/USD).
  static const double egpRate = 54.33;

  String get priceLabel {
    if (comingSoon) return 'Coming soon';
    if (isFree) return 'Free to Play';
    if (price == null) return 'See store';
    return _egp(price!);
  }

  String? get wasLabel =>
      discount > 0 && basePrice != null ? _egp(basePrice!) : null;

  static String _egp(double usd) {
    final n = (usd * egpRate).round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < n.length; i++) {
      if (i > 0 && (n.length - i) % 3 == 0) buf.write(',');
      buf.write(n[i]);
    }
    return '$buf EGP';
  }

  factory Game.fromJson(Map<String, dynamic> j) {
    List<String> strs(dynamic v) =>
        (v as List? ?? const []).whereType<String>().toList();
    return Game(
      id: j['id'] as int,
      title: j['title'] as String? ?? '',
      genre: j['genre'] as String? ?? '',
      platforms: strs(j['platforms']),
      tagline: j['tagline'] as String? ?? '',
      description: j['description'] as String? ?? '',
      price: (j['price'] as num?)?.toDouble(),
      isFree: j['isFree'] as bool? ?? false,
      discount: (j['discount'] as num?)?.toInt() ?? 0,
      basePrice: (j['basePrice'] as num?)?.toDouble(),
      rating: (j['rating'] as num?)?.toDouble(),
      ratingSource: j['ratingSource'] as String?,
      year: (j['year'] as num?)?.toInt(),
      poster: j['poster'] as String? ?? '',
      wallpaper: j['wallpaper'] as String? ?? '',
      trailer: j['trailer'] as String? ?? '',
      trailerYouTube: j['trailerYouTube'] as String? ?? '',
      store: j['store'] as String? ?? '',
      screenshots: strs(j['screenshots']),
      thumbs: strs(j['thumbs']),
      releaseDate: j['releaseDate'] as String? ?? '',
      comingSoon: j['comingSoon'] as bool? ?? false,
      isNew: j['isNew'] as bool? ?? false,
      releaseMs: (j['releaseMs'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'genre': genre,
        'platforms': platforms,
        'tagline': tagline,
        'description': description,
        'price': price,
        'isFree': isFree,
        'discount': discount,
        'basePrice': basePrice,
        'rating': rating,
        'ratingSource': ratingSource,
        'year': year,
        'poster': poster,
        'wallpaper': wallpaper,
        'trailer': trailer,
        'trailerYouTube': trailerYouTube,
        'store': store,
        'screenshots': screenshots,
        'thumbs': thumbs,
        'releaseDate': releaseDate,
        'comingSoon': comingSoon,
        'isNew': isNew,
        'releaseMs': releaseMs,
      };
}
