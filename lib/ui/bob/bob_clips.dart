import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Everything Bob can do, as short films rendered from his 3D model (see
/// assets/bob). All of them start and end in the same pose, or in the one
/// they are named after, so any of them can follow another without a jump.
enum BobClip {
  float,
  blink,
  look,
  swim,
  wave,
  drink,
  cheer,
  giggle,
  talk,

  /// Down with an empty glass, on and on, and up again.
  sadIn('sad_in'),
  sad,
  sadOut('sad_out'),

  sleepIn('sleep_in'),
  sleep,
  wake;

  const BobClip([this._file]);

  final String? _file;

  String get asset => 'assets/bob/${_file ?? name}.webp';

  /// Nothing is lost by hurrying through these.
  bool get isIdle => switch (this) {
    float || blink || look || sad || sleep => true,
    _ => false,
  };

  /// Frames a second. The slow ones do with half as many.
  int get fps => isIdle ? 15 : 30;

  /// Kept open, as they come back all the time.
  bool get _isCommon => isIdle || this == swim;
}

/// Single pictures of Bob: for people who prefer less motion, and until the
/// first film runs.
enum BobStill {
  calm,
  wave,
  cheer,
  sad,
  sleep;

  String get asset => 'assets/bob/still_$name.webp';

  static final _images = <BobStill, ui.Image>{};

  /// The ones the app itself can't do without.
  static const _basic = [calm, sad, sleep];

  /// Null as long as [load] hasn't finished.
  ui.Image? get image => _images[this];

  static Future<void> load([List<BobStill> stills = _basic]) =>
      Future.wait([for (final still in stills) still._load()]);

  Future<void> _load() async {
    if (_images.containsKey(this)) return;
    try {
      final codec = await _open(asset);
      _images[this] = (await codec.getNextFrame()).image;
      codec.dispose();
    } catch (e) {
      debugPrint('Bob $name: $e');
    }
  }
}

Future<ui.Codec> _open(String asset) async =>
    ui.instantiateImageCodecFromBuffer(await rootBundle.loadBuffer(asset));

/// Plays one clip after the other, decoding only a few frames ahead.
class BobPlayer {
  BobPlayer(this._choose);

  /// What to play when the current clip is about to end.
  final BobClip Function() _choose;

  static const _ahead = 3;

  final _ready = Queue<(ui.Image, BobClip, double)>();
  final _codecs = <BobClip, ui.Codec>{};

  /// The frame to draw, its clip and how far into it that is, from 0 to 1.
  ui.Image? image;
  BobClip clip = BobClip.float;
  double progress = 0;

  ui.Codec? _codec;
  BobClip _loading = BobClip.float;
  int _next = 0;
  double _due = 1;
  bool _busy = false;
  bool _closed = false;

  void step(double dt, {double rate = 1}) {
    _due += dt * clip.fps * rate;
    while (_due >= 1) {
      if (_ready.isEmpty) {
        _due = 1;
        break;
      }
      _due--;
      image?.dispose();
      final next = _ready.removeFirst();
      image = next.$1;
      clip = next.$2;
      progress = next.$3;
    }
    _fill();
  }

  Future<void> _fill() async {
    if (_busy || _closed) return;
    _busy = true;
    try {
      while (_ready.length < _ahead && !_closed) {
        if (_codec == null || _next == _codec!.frameCount) {
          if (!_loading._isCommon) _codecs.remove(_loading)?.dispose();
          _codec = null;
          _loading = _choose();
          // A codec that has shown its last frame goes on with the first.
          _codec = _codecs[_loading] ??= await _open(_loading.asset);
          _next = 0;
        }
        final frame = await _codec!.getNextFrame();
        if (_closed) {
          frame.image.dispose();
          break;
        }
        _ready.add((frame.image, _loading, _next / _codec!.frameCount));
        _next++;
      }
    } catch (e) {
      // The still picture stays.
      debugPrint('Bob ${_loading.name}: $e');
      _closed = true;
    }
    _busy = false;
    if (_closed) _release();
  }

  void _release() {
    for (final (image, _, _) in _ready) {
      image.dispose();
    }
    _ready.clear();
    for (final codec in _codecs.values) {
      codec.dispose();
    }
    _codecs.clear();
  }

  void dispose() {
    _closed = true;
    image?.dispose();
    image = null;
    // Otherwise the decoder is still at it and cleans up when it is done.
    if (!_busy) _release();
  }
}
