import 'package:flutter/material.dart';

/// App-wide constants for texts, colors, and configuration
class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:8080';
  static const String analyzeEndpoint = '/api/v1/analyze';
  static const String aiChatEndpoint = '/api/ai/chat';
  
  // Auth Endpoints
  static const String registerEndpoint = '/api/v1/auth/register';
  static const String loginEndpoint = '/api/v1/auth/login';
  static const String refreshEndpoint = '/api/v1/auth/refresh';
  static const String logoutEndpoint = '/api/v1/auth/logout';
  static const String profileEndpoint = '/api/v1/auth/me';
  static const String forgotPasswordEndpoint = '/api/v1/auth/forgot-password';
  static const String resetPasswordEndpoint = '/api/v1/auth/reset-password';
  
  // Static Pages Endpoints
  static const String termsEndpoint = '/api/v1/terms';
  static const String privacyEndpoint = '/api/v1/privacy';
  
  // Text Constants
  static const String checkButton = 'Проверить';
  static const String errorTitle = 'Ошибка';
  static const String networkError = 'Ошибка сети. Проверьте подключение.';
  static const String invalidUrlError = 'Неверный формат URL';
  static const String emptyUrlError = 'Введите URL сайта';
  static const String safeWebsite = 'Надёжный сайт';
  static const String mediumRisk = 'Средний риск';
  static const String dangerousWebsite = 'Опасный сайт';
  static const String unavailableWebsite = 'Сайт недоступен';
  
  
  // Color Constants
  static const Color safeColor = Color(0xFF10B981); // Modern Green
  static const Color mediumColor = Color(0xFFF59E0B); // Modern Amber
  static const Color dangerousColor = Color(0xFFEF4444); // Modern Red
  static const Color primaryColor = Color(0xFF8B5CF6); // Purple
  static const Color secondaryColor = Color(0xFF06B6D4); // Cyan
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color cardBackgroundColor = Colors.white;
  
  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF8B5CF6),
    Color(0xFF6366F1),
  ];
  
  static const List<Color> backgroundGradient = [
    Color(0xFFF8FAFC),
    Color(0xFFE0E7FF),
  ];
  
  // Score Thresholds
  static const double safeThreshold = 80.0;
  static const double mediumThreshold = 50.0;
  
  // UI Constants
  static const double cardElevation = 8.0;
  static const double borderRadius = 20.0;
  static const double padding = 16.0;
  static const double spacing = 12.0;
  static const double iconSize = 24.0;
  static const double headerIconSize = 100.0;
  
  /// Get color based on score
  static Color getScoreColor(double score) {
    if (score >= safeThreshold) {
      return safeColor;
    } else if (score >= mediumThreshold) {
      return mediumColor;
    } else {
      return dangerousColor;
    }
  }
  
  /// Get status text based on score
  static String getScoreStatus(double score) {
    if (score >= safeThreshold) {
      return safeWebsite;
    } else if (score >= mediumThreshold) {
      return mediumRisk;
    } else {
      return dangerousWebsite;
    }
  }
}
