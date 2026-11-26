// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/utils/image_url.dart - CORS-safe image URLs on the web.
import 'package:flutter/foundation.dart' show kIsWeb;

/// The FreeToGame image host does not send CORS headers, which is fine on
/// Android/iOS but blocks image loading in the browser. On the web we route
/// images through images.weserv.nl (a free image proxy that adds CORS
/// headers); on mobile the original URL is used directly.
String storeImageUrl(String url) {
  if (!kIsWeb || url.isEmpty) return url;
  return url.replaceFirst('https://', 'https://images.weserv.nl/?url=ssl:');
}
