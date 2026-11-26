// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/services/ambient_sound.dart - low ambient drone (same idea as the React store).
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Generates a 4 second seamless drone (55 Hz sine pair + 111 Hz triangle)
/// at runtime and loops it quietly. No audio file is bundled.
class AmbientSound {
  AmbientSound._();
  static final AmbientSound instance = AmbientSound._();

  final ValueNotifier<bool> on = ValueNotifier(false);
  AudioPlayer? _player;
  Uint8List? _wav;

  Uint8List _buildWav() {
    const rate = 8000;
    const seconds = 4;
    final n = rate * seconds;
    final data = ByteData(44 + n * 2);
    void str(int o, String s) {
      for (var i = 0; i < s.length; i++) {
        data.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    data.setUint32(4, 36 + n * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, rate, Endian.little);
    data.setUint32(28, rate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    str(36, 'data');
    data.setUint32(40, n * 2, Endian.little);
    for (var i = 0; i < n; i++) {
      final t = i / rate;
      final tri = 2 * (2 * ((111 * t) % 1) - 1).abs() - 1;
      final v =
          0.4 * math.sin(2 * math.pi * 55 * t) +
          0.4 * math.sin(2 * math.pi * 55.5 * t) +
          0.2 * tri;
      data.setInt16(44 + i * 2, (v * 30000).round(), Endian.little);
    }
    return data.buffer.asUint8List();
  }

  Future<void> toggle() async {
    if (on.value) {
      await _player?.stop();
      on.value = false;
      return;
    }
    try {
      _wav ??= _buildWav();
      final p = _player ??= AudioPlayer();
      await p.setReleaseMode(ReleaseMode.loop);
      await p.setVolume(0.35);
      await p.play(BytesSource(_wav!, mimeType: 'audio/wav'));
      on.value = true;
    } catch (_) {
      on.value = false;
    }
  }
}
