import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/food_analysis.dart';
import '../services/food_api_service.dart';
import '../services/history_service.dart';

enum AnalysisState { idle, loading, success, error }

class FoodAnalysisProvider extends ChangeNotifier {
  final FoodApiService _api;
  final HistoryService _historyService;
  Timer? _healthPollTimer;
  bool _isCheckingHealth = false;
  static const Duration _healthCheckInterval = Duration(seconds: 12);

  FoodAnalysisProvider({FoodApiService? api, HistoryService? historyService})
      : _api = api ?? FoodApiService(),
        _historyService = historyService ?? HistoryService() {
    unawaited(_loadSavedUrl());
    unawaited(checkHealth());
    _healthPollTimer = Timer.periodic(_healthCheckInterval, (_) {
      unawaited(checkHealth());
    });
  }

  Future<void> _loadSavedUrl() async {
    final saved = await _historyService.loadApiUrl();
    if (saved != null && saved.isNotEmpty) {
      _api.updateBaseUrl(saved);
    }
  }

  AnalysisState _state = AnalysisState.idle;
  AnalysisState get state => _state;

  final List<File> _images = [];
  List<File> get images => List.unmodifiable(_images);
  bool get hasImages => _images.isNotEmpty;
  bool get canAddImage => _images.length < 3;

  FoodAnalysisResponse? _result;
  FoodAnalysisResponse? get result => _result;

  String _error = '';
  String get error => _error;

  bool _serverHealthy = false;
  bool get serverHealthy => _serverHealthy;

  String get serverUrl => _api.baseUrl;

  // -----------------------------------------------------------------------
  // Image management
  // -----------------------------------------------------------------------

  void addImage(File file) {
    if (_images.length >= 3) return;
    _images.add(file);
    _result = null;
    _error = '';
    notifyListeners();
  }

  void removeImage(int index) {
    if (index < 0 || index >= _images.length) return;
    _images.removeAt(index);
    _result = null;
    _error = '';
    notifyListeners();
  }

  void clearAll() {
    _images.clear();
    _result = null;
    _error = '';
    _state = AnalysisState.idle;
    notifyListeners();
  }

  // -----------------------------------------------------------------------
  // Analysis
  // -----------------------------------------------------------------------

  Future<void> analyze() async {
    if (_images.isEmpty) return;

    _state = AnalysisState.loading;
    _error = '';
    notifyListeners();

    try {
      final response = _images.length == 1
          ? await _api.analyzeFood(_images.first)
          : await _api.analyzeFoodMulti(_images);

      _result = response;
      _state = AnalysisState.success;
    } catch (e) {
      _error = _friendlyError(e.toString());
      _state = AnalysisState.error;
    }
    notifyListeners();
  }

  // -----------------------------------------------------------------------
  // Server URL
  // -----------------------------------------------------------------------

  void updateServerUrl(String url) {
    _api.updateBaseUrl(url);
    unawaited(_historyService.saveApiUrl(url));
    notifyListeners();
    unawaited(checkHealth());
  }

  // -----------------------------------------------------------------------
  // Server health
  // -----------------------------------------------------------------------

  Future<void> checkHealth() async {
    if (_isCheckingHealth) return;

    _isCheckingHealth = true;
    try {
      final healthy = await _api.checkHealth();
      if (_serverHealthy == healthy) return;

      _serverHealthy = healthy;
      notifyListeners();
    } finally {
      _isCheckingHealth = false;
    }
  }

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------

  String _friendlyError(String raw) {
    if (raw.contains('SocketException') || raw.contains('Connection refused')) {
      return 'Cannot reach server. Check that the API is running and the IP address is correct.';
    }
    if (raw.contains('TimeoutException')) {
      return 'Request timed out. The model may still be warming up — try again shortly.';
    }
    return raw.replaceFirst('Exception: ', '');
  }

  @override
  void dispose() {
    _healthPollTimer?.cancel();
    super.dispose();
  }
}
