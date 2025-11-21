import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/site_result.dart';
import '../models/analyze_request.dart';
import '../models/auth_request.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
import '../../core/constants/app_constants.dart';
import '../../core/exceptions/api_exception.dart';
import 'auth_service.dart';

/// Service class for API communication with backend
class ApiService {
  final http.Client _client;
  final AuthService _authService;

  ApiService({
    http.Client? client,
    AuthService? authService,
  }) : _client = client ?? http.Client(),
       _authService = authService ?? AuthService();

  /// Get headers with authentication token
  Future<Map<String, String>> _getHeaders({bool includeAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    if (includeAuth) {
      final accessToken = await _authService.getAccessToken();
      if (accessToken != null) {
        headers['Authorization'] = 'Bearer $accessToken';
      }
    }
    return headers;
  }

  /// Analyze a website URL and return the trust score result
  /// Optional provider/model allow choosing AI backend
  /// Throws [ApiException] if the request fails
  Future<SiteResult> analyzeWebsite(String url, {String? provider, String? model}) async {
    try {
      final request = AnalyzeRequest(url: url, provider: provider, model: model);
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.analyzeEndpoint}');
      final headers = await _getHeaders(includeAuth: true);

      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return SiteResult.fromJson(jsonData);
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? AppConstants.invalidUrlError);
      } else if (response.statusCode == 402) {
        // Payment Required -> premium gating
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        final msg = (errorData['error'] as String?) ?? 'Требуется подписка';
        final requires = (errorData['requires_subscription'] as bool?) ?? true;
        throw ApiException(msg, requiresSubscription: requires);
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  // ===== Billing API =====

  Future<List<Map<String, dynamic>>> listPlans() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/api/v1/billing/plans');
      final headers = await _getHeaders(includeAuth: true);
      final response = await _client.get(uri, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final plans = (data['plans'] as List).cast<Map<String, dynamic>>();
        return plans;
      }
      throw ApiException('Server error: ${response.statusCode}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getBillingInfo() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/api/v1/billing/info');
      final headers = await _getHeaders(includeAuth: true);
      final response = await _client.get(uri, headers: headers);
      if (response.statusCode == 200) {
        return (jsonDecode(response.body) as Map<String, dynamic>);
      }
      throw ApiException('Server error: ${response.statusCode}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  Future<void> addCard({required String cardNumber, required int expMonth, required int expYear, required String cvc}) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/api/v1/billing/card');
      final headers = await _getHeaders(includeAuth: true);
      final body = jsonEncode({
        'card_number': cardNumber,
        'exp_month': expMonth,
        'exp_year': expYear,
        'cvc': cvc,
      });
      final response = await _client.post(uri, headers: headers, body: body);
      if (response.statusCode != 200) {
        final err = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(err['error'] ?? 'Не удалось добавить карту');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  Future<String> subscribe({required String planId}) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/api/v1/billing/subscribe');
      final headers = await _getHeaders(includeAuth: true);
      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode({'plan_id': planId}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['access_token'] as String;
      }
      final err = jsonDecode(response.body) as Map<String, dynamic>;
      throw ApiException(err['error'] ?? 'Не удалось оформить подписку');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  Future<String> unsubscribe() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/api/v1/billing/unsubscribe');
      final headers = await _getHeaders(includeAuth: true);
      final response = await _client.post(uri, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['access_token'] as String;
      }
      final err = jsonDecode(response.body) as Map<String, dynamic>;
      throw ApiException(err['error'] ?? 'Не удалось отменить подписку');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }


  /// Register a new user
  /// Throws [ApiException] if the request fails
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.registerEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthResponse.fromJson(jsonData);
      } else if (response.statusCode == 409) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? 'Пользователь уже существует');
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? 'Неверные данные');
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Login user
  /// Throws [ApiException] if the request fails
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.loginEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthResponse.fromJson(jsonData);
      } else if (response.statusCode == 401) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? 'Неверный email или пароль');
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? 'Неверные данные');
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Refresh access token
  /// Throws [ApiException] if the request fails
  Future<TokenResponse> refreshToken(RefreshTokenRequest request) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.refreshEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return TokenResponse.fromJson(jsonData);
      } else if (response.statusCode == 401) {
        throw ApiException('Недействительный refresh token');
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Logout user
  /// Throws [ApiException] if the request fails
  Future<void> logout(RefreshTokenRequest request) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.logoutEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode != 200) {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Get user profile
  /// Throws [ApiException] if the request fails
  Future<User> getProfile() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.profileEndpoint}');
      final headers = await _getHeaders(includeAuth: true);

      final response = await _client.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return User.fromJson(jsonData);
      } else if (response.statusCode == 401) {
        throw ApiException('Не аутентифицирован');
      } else if (response.statusCode == 404) {
        throw ApiException('Пользователь не найден');
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Request password reset (forgot password)
  /// Throws [ApiException] if the request fails
  Future<Map<String, dynamic>> forgotPassword(ForgotPasswordRequest request) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.forgotPasswordEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return jsonData;
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? 'Неверные данные');
      } else if (response.statusCode == 500) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? 'Ошибка сервера');
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Reset password with token
  /// Throws [ApiException] if the request fails
  Future<Map<String, dynamic>> resetPassword(ResetPasswordRequest request) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.resetPasswordEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return jsonData;
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(errorData['error'] ?? 'Неверный или истекший токен');
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Get Terms of Service content
  /// Throws [ApiException] if the request fails
  Future<Map<String, dynamic>> getTerms() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.termsEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return jsonData;
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Get Privacy Policy content
  /// Throws [ApiException] if the request fails
  Future<Map<String, dynamic>> getPrivacy() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.privacyEndpoint}');
      final headers = await _getHeaders();

      final response = await _client.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return jsonData;
      } else {
        throw ApiException('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// AI Chat via backend Groq proxy
  /// Returns the reply string. Throws [ApiException] on failure
  Future<String> aiChat(String prompt, {String model = 'llama-3.1-70b-versatile', int maxTokens = 256, double temperature = 0.7}) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.aiChatEndpoint}');
      final headers = await _getHeaders();
      final body = jsonEncode({
        'prompt': prompt,
        'model': model,
        'max_tokens': maxTokens,
        'temperature': temperature,
      });

      final response = await _client.post(uri, headers: headers, body: body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final reply = data['reply'] as String?;
        if (reply == null) {
          throw ApiException('Invalid AI response');
        }
        return reply;
      }
      final err = jsonDecode(response.body);
      if (err is Map<String, dynamic>) {
        throw ApiException(err['error']?.toString() ?? 'AI error: ${response.statusCode}');
      }
      throw ApiException('AI error: ${response.statusCode}');
    } on http.ClientException {
      throw ApiException(AppConstants.networkError);
    } on FormatException {
      throw ApiException('Invalid response format');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: ${e.toString()}');
    }
  }

  /// Dispose the HTTP client
  void dispose() {
    _client.close();
  }
}
