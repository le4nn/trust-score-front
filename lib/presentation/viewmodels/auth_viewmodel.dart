import 'package:flutter/foundation.dart';
import '../../data/models/user.dart';
import '../../data/models/auth_request.dart';
import '../../data/services/api_service.dart';
import '../../data/services/auth_service.dart';
import '../../core/exceptions/api_exception.dart';

/// ViewModel for authentication state management
class AuthViewModel extends ChangeNotifier {
  final ApiService _apiService;
  final AuthService _authService;

  // State variables
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;

  AuthViewModel({
    ApiService? apiService,
    AuthService? authService,
  }) : _apiService = apiService ?? ApiService(),
       _authService = authService ?? AuthService() {
    _initializeAuth();
  }

  /// Add billing card (mock)
  Future<bool> addCard({required String cardNumber, required int expMonth, required int expYear, required String cvc}) async {
    try {
      await _apiService.addCard(cardNumber: cardNumber, expMonth: expMonth, expYear: expYear, cvc: cvc);
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Не удалось добавить карту');
      return false;
    }
  }

  /// Subscribe to a plan and update access token and profile
  Future<bool> subscribe(String planId) async {
    _setLoading(true);
    try {
      final accessToken = await _apiService.subscribe(planId: planId);
      await _authService.saveAccessToken(accessToken);
      await refreshProfile();
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Не удалось оформить подписку');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Unsubscribe and update access token and profile
  Future<bool> unsubscribePlan() async {
    _setLoading(true);
    try {
      final accessToken = await _apiService.unsubscribe();
      await _authService.saveAccessToken(accessToken);
      await refreshProfile();
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (_) {
      _setError('Не удалось отменить подписку');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  bool get hasError => _errorMessage != null;

  /// Initialize authentication state from local storage
  Future<void> _initializeAuth() async {
    try {
      _isAuthenticated = await _authService.isAuthenticated();
      
      if (_isAuthenticated) {
        _currentUser = await _authService.getUser();
        
        // Check if token needs refresh
        if (await _authService.needsTokenRefresh()) {
          await _refreshToken();
        }
      }
      
      notifyListeners();
    } catch (e) {
      // If initialization fails, clear auth data
      await _clearAuthState();
    }
  }

  /// Register a new user
  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    if (_isLoading) return false;

    _setLoading(true);
    _clearError();

    try {
      // Validate input
      if (email.trim().isEmpty || password.trim().isEmpty || name.trim().isEmpty) {
        _setError('Все поля обязательны для заполнения');
        return false;
      }

      if (!_isValidEmail(email)) {
        _setError('Неверный формат email');
        return false;
      }

      if (password.length < 6) {
        _setError('Пароль должен содержать минимум 6 символов');
        return false;
      }

      final request = RegisterRequest(
        email: email.trim(),
        password: password,
        name: name.trim(),
      );

      final authResponse = await _apiService.register(request);
      
      // Save auth data
      await _authService.saveAuthData(authResponse);
      
      // Update state
      _currentUser = authResponse.user;
      _isAuthenticated = true;
      
      notifyListeners();
      return true;

    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Произошла ошибка при регистрации');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    if (_isLoading) return false;

    _setLoading(true);
    _clearError();

    try {
      // Validate input
      if (email.trim().isEmpty || password.trim().isEmpty) {
        _setError('Введите email и пароль');
        return false;
      }

      if (!_isValidEmail(email)) {
        _setError('Неверный формат email');
        return false;
      }

      final request = LoginRequest(
        email: email.trim(),
        password: password,
      );

      final authResponse = await _apiService.login(request);
      
      // Save auth data
      await _authService.saveAuthData(authResponse);
      
      // Update state
      _currentUser = authResponse.user;
      _isAuthenticated = true;
      
      notifyListeners();
      return true;

    } on ApiException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Произошла ошибка при входе');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout user
  Future<void> logout() async {
    if (_isLoading) return;

    _setLoading(true);

    try {
      final refreshToken = await _authService.getRefreshToken();
      
      if (refreshToken != null) {
        final request = RefreshTokenRequest(refreshToken: refreshToken);
        await _apiService.logout(request);
      }
    } catch (e) {
      // Even if logout API fails, we still clear local data
      debugPrint('Logout API failed: $e');
    } finally {
      await _clearAuthState();
      _setLoading(false);
    }
  }

  /// Refresh access token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _authService.getRefreshToken();
      
      if (refreshToken == null) {
        await _clearAuthState();
        return false;
      }

      final request = RefreshTokenRequest(refreshToken: refreshToken);
      final tokenResponse = await _apiService.refreshToken(request);
      
      // Save new tokens
      await _authService.saveTokens(tokenResponse);
      
      return true;

    } catch (e) {
      // If refresh fails, clear auth state
      await _clearAuthState();
      return false;
    }
  }

  /// Get fresh user profile from server
  Future<void> refreshProfile() async {
    if (!_isAuthenticated || _isLoading) return;

    _setLoading(true);

    try {
      final user = await _apiService.getProfile();
      
      // Update local storage and state
      await _authService.updateUser(user);
      _currentUser = user;
      
      notifyListeners();

    } on ApiException catch (e) {
      if (e.message.contains('аутентифицирован')) {
        // Token expired, try to refresh
        final refreshed = await _refreshToken();
        if (refreshed) {
          // Retry getting profile
          await refreshProfile();
        }
      } else {
        _setError(e.message);
      }
    } catch (e) {
      _setError('Ошибка получения профиля');
    } finally {
      _setLoading(false);
    }
  }

  /// Clear authentication state
  Future<void> _clearAuthState() async {
    await _authService.clearAuthData();
    _currentUser = null;
    _isAuthenticated = false;
    _clearError();
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _clearError();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email);
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
