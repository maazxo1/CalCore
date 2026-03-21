import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;

import '../models/food_analysis.dart';

class FoodApiService {
  String _baseUrl;
  String get baseUrl => _baseUrl;

  static const String _baseUrlFromEnv = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String _androidLanBaseUrl = String.fromEnvironment(
    'API_BASE_URL_ANDROID_LAN',
    defaultValue: 'http://192.168.18.3:8000',
  );

  FoodApiService({String? baseUrl})
    : _baseUrl = _normalizeBaseUrl(baseUrl ?? _resolveDefaultBaseUrl());

  static String _resolveDefaultBaseUrl() {
    if (_baseUrlFromEnv.trim().isNotEmpty) {
      return _baseUrlFromEnv.trim();
    }

    // Local testing defaults:
    // - Android real device uses LAN IP by default (override with env if needed).
    // - Android emulator uses 10.0.2.2 for host loopback as fallback.
    // - iOS simulator/web/desktop use localhost.
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _androidLanBaseUrl;
    }
    return 'http://127.0.0.1:8000';
  }

  static String _normalizeBaseUrl(String raw) {
    return raw.trim().replaceAll(RegExp(r'/+$'), '');
  }

  void updateBaseUrl(String url) {
    _baseUrl = _normalizeBaseUrl(url);
  }

  /// Analyse a single food image.
  /// Uses /analyze endpoint; defaults match backend defaults.
  Future<FoodAnalysisResponse> analyzeFood(
    File imageFile, {
    double detectionConf = 0.35,
    double classificationConf = 0.60,
  }) async {
    final uri = Uri.parse('$baseUrl/analyze').replace(
      queryParameters: {
        'detection_conf': detectionConf.toString(),
        'classification_conf': classificationConf.toString(),
      },
    );

    final request = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final streamed = await request.send().timeout(const Duration(seconds: 120));
    final response = await http.Response.fromStream(streamed);
    final payload = _decodeBody(response.body);

    if (response.statusCode == 200) {
      return FoodAnalysisResponse.fromJson(payload);
    }
    throw _apiException(response.statusCode, payload);
  }

  /// Analyse 1-3 images of the same meal (/analyze_multi).
  Future<FoodAnalysisResponse> analyzeFoodMulti(
    List<File> imageFiles, {
    double detectionConf = 0.35,
    double classificationConf = 0.60,
  }) async {
    if (imageFiles.isEmpty || imageFiles.length > 3) {
      throw ArgumentError('Provide 1-3 images');
    }

    final uri = Uri.parse('$baseUrl/analyze_multi').replace(
      queryParameters: {
        'detection_conf': detectionConf.toString(),
        'classification_conf': classificationConf.toString(),
      },
    );

    final request = http.MultipartRequest('POST', uri);
    for (final file in imageFiles) {
      request.files.add(await http.MultipartFile.fromPath('files', file.path));
    }

    final streamed = await request.send().timeout(const Duration(seconds: 180));
    final response = await http.Response.fromStream(streamed);
    final payload = _decodeBody(response.body);

    if (response.statusCode == 200) {
      return FoodAnalysisResponse.fromJson(payload);
    }
    throw _apiException(response.statusCode, payload);
  }

  /// Returns true if the server is reachable and models are loaded.
  Future<bool> checkHealth() async {
    for (final candidateBaseUrl in _healthCheckCandidates()) {
      final healthy = await _checkHealthAt(candidateBaseUrl);
      if (healthy) {
        _baseUrl = candidateBaseUrl;
        return true;
      }
    }
    return false;
  }

  Iterable<String> _healthCheckCandidates() sync* {
    final candidates = <String>[
      _baseUrl,
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        _androidLanBaseUrl,
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        'http://10.0.2.2:8000',
    ];

    final seen = <String>{};
    for (final candidate in candidates) {
      final normalized = _normalizeBaseUrl(candidate);
      if (normalized.isEmpty || !seen.add(normalized)) continue;
      yield normalized;
    }
  }

  Future<bool> _checkHealthAt(String candidateBaseUrl) async {
    try {
      final response = await http
          .get(Uri.parse('$candidateBaseUrl/health'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return false;

      final body = _decodeBody(response.body);
      return body['models_loaded'] == true;
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> _decodeBody(String raw) {
    final decoded = json.decode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    throw Exception('Invalid API response format');
  }

  Exception _apiException(int statusCode, Map<String, dynamic> body) {
    final detail = body['detail'];
    final message = body['message'];
    if (detail is String && detail.trim().isNotEmpty) {
      return Exception(detail.trim());
    }
    if (message is String && message.trim().isNotEmpty) {
      return Exception(message.trim());
    }
    return Exception('API error $statusCode');
  }
}
