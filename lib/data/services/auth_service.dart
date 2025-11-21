import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/auth_response.dart';

/// Service for managing authentication tokens and user data
class AuthService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';
  static const String _expiresAtKey = 'expires_at';

  /// Save authentication data to local storage
  Future<void> saveAuthData(AuthResponse authResponse) async {
    final prefs = await SharedPreferences.getInstance();
    
    await Future.wait([
      prefs.setString(_accessTokenKey, authResponse.accessToken),
      prefs.setString(_refreshTokenKey, authResponse.refreshToken),
      prefs.setString(_userKey, jsonEncode(authResponse.user.toJson())),
      prefs.setString(_expiresAtKey, authResponse.expiresAt.toIso8601String()),
    ]);
  }

  /// Save new tokens after refresh
  Future<void> saveTokens(TokenResponse tokenResponse) async {
    final prefs = await SharedPreferences.getInstance();
    
    await Future.wait([
      prefs.setString(_accessTokenKey, tokenResponse.accessToken),
      prefs.setString(_refreshTokenKey, tokenResponse.refreshToken),
      prefs.setString(_expiresAtKey, tokenResponse.expiresAt.toIso8601String()),
    ]);
  }

  /// Get access token from local storage
  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  /// Get refresh token from local storage
  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  /// Get user data from local storage
  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    
    if (userJson != null) {
      try {
        final userData = jsonDecode(userJson) as Map<String, dynamic>;
        return User.fromJson(userData);
      } catch (e) {
        // If parsing fails, clear corrupted data
        await clearAuthData();
        return null;
      }
    }
    
    return null;
  }

  /// Get token expiration time
  Future<DateTime?> getTokenExpiresAt() async {
    final prefs = await SharedPreferences.getInstance();
    final expiresAtString = prefs.getString(_expiresAtKey);
    
    if (expiresAtString != null) {
      try {
        return DateTime.parse(expiresAtString);
      } catch (e) {
        return null;
      }
    }
    
    return null;
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final accessToken = await getAccessToken();
    final user = await getUser();
    
    return accessToken != null && user != null;
  }

  /// Check if access token is expired
  Future<bool> isTokenExpired() async {
    final expiresAt = await getTokenExpiresAt();
    
    if (expiresAt == null) return true;
    
    // Add 1 minute buffer to avoid edge cases
    final now = DateTime.now().add(const Duration(minutes: 1));
    return now.isAfter(expiresAt);
  }

  /// Check if refresh token is needed
  Future<bool> needsTokenRefresh() async {
    final isAuth = await isAuthenticated();
    final isExpired = await isTokenExpired();
    
    return isAuth && isExpired;
  }

  /// Clear all authentication data
  Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    
    await Future.wait([
      prefs.remove(_accessTokenKey),
      prefs.remove(_refreshTokenKey),
      prefs.remove(_userKey),
      prefs.remove(_expiresAtKey),
    ]);
  }

  /// Update user data in local storage
  Future<void> updateUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  /// Save only a new access token (e.g., after subscription change)
  Future<void> saveAccessToken(String accessToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
  }
}
