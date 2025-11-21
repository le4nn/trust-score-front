import 'package:flutter/foundation.dart';
import '../../data/models/site_result.dart';
import '../../data/services/api_service.dart';
import '../../core/exceptions/api_exception.dart';

/// ViewModel for managing trust score checking logic and state
class TrustScoreViewModel extends ChangeNotifier {
  final ApiService _apiService;

  TrustScoreViewModel({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // State variables
  SiteResult? _result;
  bool _isLoading = false;
  String? _errorMessage;
  bool _requiresSubscription = false;
  bool _aiLoading = false;
  String? _aiReply;
  String? _aiError;

  // Getters
  SiteResult? get result => _result;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasResult => _result != null;
  bool get requiresSubscription => _requiresSubscription;
  bool get aiLoading => _aiLoading;
  String? get aiReply => _aiReply;
  String? get aiError => _aiError;

  /// Analyze a website URL
  Future<void> analyzeWebsite(String url, {String? provider, String? model}) async {
    // Clear previous state
    _errorMessage = null;
    _result = null;
    _requiresSubscription = false;
    
    // Validate URL
    if (url.trim().isEmpty) {
      _errorMessage = 'Введите URL сайта';
      notifyListeners();
      return;
    }

    // Basic URL validation
    final urlPattern = RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$',
      caseSensitive: false,
    );
    
    if (!urlPattern.hasMatch(url)) {
      _errorMessage = 'Неверный формат URL';
      notifyListeners();
      return;
    }

    // Start loading
    _isLoading = true;
    notifyListeners();

    try {
      // Make API call
      _result = await _apiService.analyzeWebsite(url, provider: provider, model: model);
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _requiresSubscription = e.requiresSubscription;
      _result = null;
    } catch (e) {
      _errorMessage = 'Произошла ошибка: ${e.toString()}';
      _result = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> askAI(String prompt, {String model = 'llama-3.1-70b-versatile', int maxTokens = 256, double temperature = 0.7}) async {
    _aiError = null;
    _aiReply = null;
    if (prompt.trim().isEmpty) {
      _aiError = 'Введите вопрос';
      notifyListeners();
      return;
    }
    _aiLoading = true;
    notifyListeners();
    try {
      _aiReply = await _apiService.aiChat(prompt, model: model, maxTokens: maxTokens, temperature: temperature);
      _aiError = null;
    } on ApiException catch (e) {
      _aiError = e.message;
      _aiReply = null;
    } catch (e) {
      _aiError = 'Произошла ошибка: ${e.toString()}';
      _aiReply = null;
    } finally {
      _aiLoading = false;
      notifyListeners();
    }
  }

  /// Clear the current result
  void clearResult() {
    _result = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
