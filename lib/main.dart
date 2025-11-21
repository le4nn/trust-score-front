import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'presentation/viewmodels/trust_score_viewmodel.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'presentation/views/auth_wrapper.dart';
import 'presentation/views/login_screen.dart';
import 'presentation/views/register_screen.dart';
import 'presentation/views/forgot_password_screen.dart';
import 'presentation/views/reset_password_screen.dart';
import 'presentation/views/home_screen.dart';
import 'presentation/views/terms_screen.dart';
import 'presentation/views/privacy_screen.dart';
import 'presentation/views/subscription_screen.dart';
import 'core/constants/app_constants.dart';

// Router configuration
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const AuthWrapper(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) {
        final token = state.uri.queryParameters['token'] ?? '';
        if (token.isEmpty) {
          return const Scaffold(
            body: Center(
              child: Text('Неверная ссылка для сброса пароля'),
            ),
          );
        }
        return ResetPasswordScreen(token: token);
      },
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/terms',
      builder: (context, state) => const TermsScreen(),
    ),
    GoRoute(
      path: '/privacy',
      builder: (context, state) => const PrivacyScreen(),
    ),
    GoRoute(
      path: '/subscription',
      builder: (context, state) => const SubscriptionScreen(),
    ),
  ],
);

void main() {
  runApp(const TrustScoreApp());
}

class TrustScoreApp extends StatelessWidget {
  const TrustScoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => TrustScoreViewModel()),
      ],
      child: MaterialApp.router(
        title: 'Проверка интернет-магазинов',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppConstants.primaryColor,
            brightness: Brightness.light,
          ),
          cardTheme: CardTheme(
            elevation: AppConstants.cardElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
            ),
            filled: true,
          ),
        ),
        routerConfig: _router,
      ),
    );
  }
}
