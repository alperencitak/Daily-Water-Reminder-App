import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../data/water_repository.dart';
import 'analysis.dart';

/// Why an AI call didn't work, in terms the UI can explain.
enum AiFailure {
  offline,

  /// This month's free use is gone, or only members may ask for this.
  freeUsedUp,

  /// A Plus member reached today's limit.
  dailyLimit,
  declined,
  unavailable,
}

class AiException implements Exception {
  const AiException(this.failure);

  final AiFailure failure;

  @override
  String toString() => 'AiException(${failure.name})';
}

/// What the server counts apart. The names are part of its answers.
enum AiFeature { analysis, plan, measure }

/// What everyone can use for free each calendar month, as set in
/// server/wrangler.jsonc. Shown until the server has said how much is left.
const freePerMonth = 1;

/// Proof of an active subscription, checked by the server with Google Play.
typedef PurchaseProof = ({String productId, String token});

/// Talks to the backend in /server. The app never holds an AI key: the server
/// checks the subscription, counts the usage and calls the model.
class AiClient {
  AiClient(this._repo, {http.Client? client, this.baseUrl = _configuredUrl})
    : _http = client ?? http.Client();

  /// Set at build time: --dart-define=BOB_API_URL=https://...
  static const _configuredUrl = String.fromEnvironment('BOB_API_URL');

  final WaterRepository _repo;
  final http.Client _http;
  final String baseUrl;

  bool get isConfigured => baseUrl.isNotEmpty;

  PurchaseProof? _purchase;
  String? _token;
  DateTime _expires = DateTime(0);

  static const _usageKey = 'ai_left_v1';

  /// Uses left, as last reported by the server.
  final _left = <AiFeature, int>{};

  /// The free allowance starts over with the month (in UTC, like the server).
  String get _month => DateTime.now().toUtc().toIso8601String().substring(0, 7);

  /// What is left of the free use of [feature]. Only known for free users.
  int freeLeft(AiFeature feature) => _left[feature] ?? freePerMonth;

  /// Reads what the server said last, so the app doesn't have to ask to know.
  Future<void> load() async {
    try {
      final raw = await _repo.getString(_usageKey);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (json['month'] != _month) return;
      for (final f in AiFeature.values) {
        if (json[f.name] case final int left) _left[f] = left;
      }
    } catch (_) {
      // The server knows better anyway.
    }
  }

  void _count(AiFeature feature, int left) {
    _left[feature] = left;
    if (_purchase != null || _testPlus) return;
    unawaited(
      _repo.setString(
        _usageKey,
        jsonEncode({
          'month': _month,
          for (final e in _left.entries) e.key.name: e.value,
        }),
      ),
    );
  }

  bool _testPlus = false;

  /// Asks for Plus without a purchase; servers in production say no.
  set testPlus(bool value) {
    if (value == _testPlus) return;
    _testPlus = value;
    _forget();
  }

  set purchase(PurchaseProof? value) {
    if (value?.token == _purchase?.token) return;
    _purchase = value;
    _forget();
  }

  void _forget() {
    _token = null;
    _left.clear();
    unawaited(load());
  }

  /// Written analysis of a week or month, see `periodDigest`.
  Future<Analysis> analyse(Map<String, Object?> digest) async =>
      Analysis.fromJson(
        await _call('/v1/analysis', {'data': digest}, AiFeature.analysis),
      );

  /// Personal drinking plan. [wishes] is what the user wrote about their day.
  Future<WaterPlan> plan(
    Map<String, Object?> digest, {
    required String wishes,
  }) async =>
      WaterPlan.fromJson(
        await _call('/v1/plan', {
          'data': digest,
          'wishes': wishes,
        }, AiFeature.plan),
      ) ??
      (throw const AiException(AiFailure.unavailable));

  /// How much fits into the glass or bottle on the photo.
  Future<Measurement> measure(
    Uint8List image, {
    required String locale,
  }) async => Measurement.fromJson(
    await _call('/v1/measure', {
      'locale': locale,
      'media_type': _mediaType(image),
      'image': base64Encode(image),
    }, AiFeature.measure),
  );

  /// Resized pictures are JPEG, unless the original had transparency.
  static String _mediaType(Uint8List bytes) => switch (bytes) {
    [0x89, 0x50, 0x4E, 0x47, ...] => 'image/png',
    [0x52, 0x49, 0x46, 0x46, ...] => 'image/webp',
    _ => 'image/jpeg',
  };

  /// Reports a text the user found harmful or wrong.
  Future<void> flag(String text) => _call('/v1/flag', {'text': text});

  Future<Map<String, dynamic>> _call(
    String path,
    Map<String, Object?> body, [
    AiFeature? feature,
  ]) async {
    if (!isConfigured) throw const AiException(AiFailure.unavailable);
    await _ensureSession();
    var response = await _post(path, body, _token);
    if (response.statusCode == 401) {
      // The token ran out early (e.g. the server's secret was changed).
      _token = null;
      await _ensureSession();
      response = await _post(path, body, _token);
    }
    try {
      final json = _read(response);
      if (feature != null) {
        if (json['remaining'] case final int left) _count(feature, left);
      }
      return json;
    } on AiException catch (e) {
      if (feature != null && e.failure == AiFailure.freeUsedUp) {
        _count(feature, 0);
      }
      rethrow;
    }
  }

  Future<void> _ensureSession() async {
    if (_token != null && DateTime.now().isBefore(_expires)) return;
    final purchase = _purchase;
    final json = _read(
      await _post('/v1/session', {
        'install_id': await _installId(),
        if (purchase != null)
          'purchase': {
            'product_id': purchase.productId,
            'token': purchase.token,
          },
        if (_testPlus) 'test_plus': true,
      }, null),
    );
    _token = json['token'] as String;
    if (json['remaining'] case final Map<String, dynamic> left) {
      for (final f in AiFeature.values) {
        if (left[f.name] case final int n) _count(f, n);
      }
    }
    _expires = DateTime.fromMillisecondsSinceEpoch(
      (json['expires_at'] as int) * 1000,
    ).subtract(const Duration(minutes: 1));
  }

  Future<http.Response> _post(
    String path,
    Map<String, Object?> body,
    String? token,
  ) async {
    try {
      return await _http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {
              'content-type': 'application/json',
              if (token != null) 'authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 70));
    } on TimeoutException {
      throw const AiException(AiFailure.unavailable);
    } catch (_) {
      // SocketException, HandshakeException, ClientException...
      throw const AiException(AiFailure.offline);
    }
  }

  Map<String, dynamic> _read(http.Response response) {
    Map<String, dynamic> json;
    try {
      json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const AiException(AiFailure.unavailable);
    }
    if (response.statusCode == 200) return json;
    throw AiException(switch (json['error']) {
      'free_used_up' || 'plus_only' => AiFailure.freeUsedUp,
      'daily_limit' => AiFailure.dailyLimit,
      'declined' => AiFailure.declined,
      _ => AiFailure.unavailable,
    });
  }

  /// Random id of this install, only used to count the free uses.
  Future<String> _installId() async {
    const key = 'install_id';
    final stored = await _repo.getString(key);
    if (stored != null) return stored;
    final random = Random.secure();
    final id = [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await _repo.setString(key, id);
    return id;
  }
}
