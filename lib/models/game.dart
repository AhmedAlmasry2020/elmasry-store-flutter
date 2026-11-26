// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/models/game.dart - the Game model (same catalog as the React store).
import 'package:material_ui/material_ui.dart' show Color;

/// One game of the store catalog (real Steam snapshot, see assets/games.json).
class Game {
  final String id; // "app-<steam appid>" or a manual id like "minecraft"
  final int? appid;
  final String title;
  final String genre;
  final List<String> platforms;
  final String tagline;
  final String description;
  final double? price; // USD
  final String? priceNote;
  final bool isFree;
  final int discount;
  final double? basePrice;
  final double? rating; // out of 5
  final String? ratingSource;
  final int? reviewCount;
  final int? year;
  final String poster;
  final String wallpaper;
  final String trailer; // HLS (.m3u8) url or ''
  final String trailerYouTube; // YouTube id or ''
  final String store;
  final List<String> screenshots;
  final List<String> thumbs;
  final String releaseDate;
  final int? releaseMs;
  final bool comingSoon;
  final List<Color> hues;

  const Game({
    required this.id,
    required this.appid,
    required this.title,
    required this.genre,
    required this.platforms,
    required this.tagline,
    required this.description,
    required this.price,
    required this.priceNote,
    required this.isFree,
    required this.discount,
    required this.basePrice,
    required this.rating,
    required this.ratingSource,
    required this.reviewCount,
    required this.year,
    required this.poster,
    required this.wallpaper,
    required this.trailer,
    required this.trailerYouTube,
    required this.store,
    required this.screenshots,
    required this.thumbs,
    required this.releaseDate,
    required this.releaseMs,
    required this.comingSoon,
    required this.hues,
  });

  static const _steam =
      'https://shared.akamai.steamstatic.com/store_item_assets/steam/apps';

  /// Small wide capsule used on cards (falls back to [poster]).
  String get posterSmall =>
      appid == null ? '' : '$_steam/$appid/capsule_231x87.jpg';
  String get artWide =>
      appid == null ? '' : '$_steam/$appid/capsule_616x353.jpg';

  /// Back-compat for old code.
  String get thumbnail => poster;

  bool get hasTrailer => trailer.isNotEmpty || trailerYouTube.isNotEmpty;

  /// Image used for the wallpaper section (same order as the React store).
  String get wallpaperUrl => screenshots.isNotEmpty
      ? screenshots.first
      : wallpaper.isNotEmpty
      ? wallpaper
      : artWide.isNotEmpty
      ? artWide
      : poster;

  /// Price in Egyptian pounds (same rate as the React store: 54.33 EGP/USD).
  static const double egpRate = 54.33;

  static int egp(double usd) => (usd * egpRate).round();

  String get priceLabel {
    if (price == null) {
      if (priceNote != null) return 'See store';
      return comingSoon ? 'Coming soon' : 'Coming soon';
    }
    if (isFree) return 'Free';
    return _egp(price!);
  }

  /// Long label used on the game page.
  String get priceLong {
    if (price == null) {
      return priceNote ??
          'Coming soon${releaseDate.isNotEmpty ? ' - $releaseDate' : ''}';
    }
    return isFree ? 'Free to Play' : _egp(price!);
  }

  String? get wasLabel =>
      discount > 0 && basePrice != null ? _egp(basePrice!) : null;

  static String _egp(double usd) {
    final n = egp(usd).toString();
    final buf = StringBuffer();
    for (var i = 0; i < n.length; i++) {
      if (i > 0 && (n.length - i) % 3 == 0) buf.write(',');
      buf.write(n[i]);
    }
    return '$buf EGP';
  }

  static Color _hex(String s) =>
      Color(0xFF000000 | int.parse(s.replaceFirst('#', ''), radix: 16));

  factory Game.fromJson(Map<String, dynamic> j) {
    List<String> strs(dynamic v) =>
        (v as List? ?? const []).whereType<String>().toList();
    final rawId = j['id'];
    final hues = strs(j['hues']);
    return Game(
      id: rawId is int ? 'app-$rawId' : rawId as String,
      appid: (j['appid'] as num?)?.toInt() ?? (rawId is int ? rawId : null),
      title: j['title'] as String? ?? '',
      genre: j['genre'] as String? ?? '',
      platforms: strs(j['platforms']),
      tagline: j['tagline'] as String? ?? '',
      description: j['description'] as String? ?? '',
      price: (j['price'] as num?)?.toDouble(),
      priceNote: j['priceNote'] as String?,
      isFree: j['isFree'] as bool? ?? false,
      discount: (j['discount'] as num?)?.toInt() ?? 0,
      basePrice: (j['basePrice'] as num?)?.toDouble(),
      rating: (j['rating'] as num?)?.toDouble(),
      ratingSource: j['ratingSource'] as String?,
      reviewCount: (j['reviewCount'] as num?)?.toInt(),
      year: (j['year'] as num?)?.toInt(),
      poster: j['poster'] as String? ?? '',
      wallpaper: j['wallpaper'] as String? ?? '',
      trailer: j['trailer'] as String? ?? '',
      trailerYouTube: j['trailerYouTube'] as String? ?? '',
      store: j['store'] as String? ?? '',
      screenshots: strs(j['screenshots']),
      thumbs: strs(j['thumbs']),
      releaseDate: j['releaseDate'] as String? ?? '',
      releaseMs: (j['releaseMs'] as num?)?.toInt(),
      comingSoon: j['comingSoon'] as bool? ?? false,
      hues: hues.length >= 2
          ? [_hex(hues[0]), _hex(hues[1])]
          : const [Color(0xFF3A3A55), Color(0xFF1B1B2A)],
    );
  }

  /// Only what the favorites list needs to be restored (the full game is
  /// looked up again from the catalog by id when possible).
  Map<String, dynamic> toJson() => {
    'id': id,
    'appid': appid,
    'title': title,
    'genre': genre,
    'platforms': platforms,
    'tagline': tagline,
    'description': description,
    'price': price,
    'priceNote': priceNote,
    'isFree': isFree,
    'discount': discount,
    'basePrice': basePrice,
    'rating': rating,
    'ratingSource': ratingSource,
    'reviewCount': reviewCount,
    'year': year,
    'poster': poster,
    'wallpaper': wallpaper,
    'trailer': trailer,
    'trailerYouTube': trailerYouTube,
    'store': store,
    'screenshots': screenshots,
    'thumbs': thumbs,
    'releaseDate': releaseDate,
    'releaseMs': releaseMs,
    'comingSoon': comingSoon,
    'hues': [for (final c in hues) _toHex(c)],
  };

  static String _toHex(Color c) {
    final v = c.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0')}';
  }
}

/// A classic from the Nostalgia list (Wikidata snapshot).
class Classic {
  final String id;
  final String title;
  final int year;
  final List<String> platforms;
  final List<String> genres;
  final String? series;
  final String? image;
  final String wiki;

  const Classic({
    required this.id,
    required this.title,
    required this.year,
    required this.platforms,
    required this.genres,
    required this.series,
    required this.image,
    required this.wiki,
  });

  factory Classic.fromJson(Map<String, dynamic> j) {
    List<String> strs(dynamic v) =>
        (v as List? ?? const []).whereType<String>().toList();
    return Classic(
      id: j['id'] as String,
      title: j['title'] as String? ?? '',
      year: (j['year'] as num?)?.toInt() ?? 0,
      platforms: strs(j['platforms']),
      genres: strs(j['genres']),
      series: j['series'] as String?,
      image: j['image'] as String?,
      wiki: j['wiki'] as String? ?? '',
    );
  }
}
