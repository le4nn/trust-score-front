import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../viewmodels/trust_score_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/result_card.dart';
import '../../core/constants/app_constants.dart';
import 'login_screen.dart';

/// Main home screen for the trust score checker
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _urlController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _selectedProvider = 'openrouter';
  String _selectedModel = 'mistralai/mistral-7b-instruct:free';

  final List<String> _providers = const [
    'openrouter',
    'groq',
  ];

  final List<Map<String, String>> _groqModels = const [
    {
      'value': 'llama-3.1-70b-versatile',
      'label': 'Llama 3.1 70B (Groq)'
    },
    {
      'value': 'llama-3.1-8b-instant',
      'label': 'Llama 3.1 8B Instant (Groq)'
    },
  ];

  final List<Map<String, String>> _openRouterModels = const [
    {
      'value': 'mistralai/mistral-7b-instruct:free',
      'label': 'Mistral 7B Instruct (Free)'
    },
    {
      'value': 'meta-llama/llama-3.1-8b-instruct:free',
      'label': 'Llama 3.1 8B (Free)'
    },
    {
      'value': 'google/gemini-1.5-pro',
      'label': 'Gemini 1.5 Pro (Premium)'
    },
    {
      'value': 'openai/gpt-4o-mini',
      'label': 'GPT-4o mini (Premium)'
    },
  ];

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _handleCheck() async {
    if (_formKey.currentState?.validate() ?? false) {
      final viewModel = context.read<TrustScoreViewModel>();
      final url = _urlController.text.trim();

      await viewModel.analyzeWebsite(
        url,
        provider: _selectedProvider,
        model: _selectedModel,
      );

      if (mounted && viewModel.errorMessage != null) {
        if (viewModel.requiresSubscription) {
          _showPaywallDialog(viewModel.errorMessage!);
        } else {
          _showErrorSnackBar(viewModel.errorMessage!);
        }
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showPaywallDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Требуется подписка'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                // Switch to a free model compatible with current provider
                setState(() {
                  if (_selectedProvider == 'groq') {
                    _selectedModel = _groqModels.first['value']!;
                  } else {
                    _selectedProvider = 'openrouter';
                    _selectedModel = _openRouterModels.first['value']!;
                  }
                });
                Navigator.of(context).pop();
              },
              child: const Text('Использовать бесплатную модель'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (!mounted) return;
                context.push('/subscription');
              },
              child: const Text('Оформить подписку'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выход'),
        content: const Text('Вы уверены, что хотите выйти из системы?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final authViewModel = context.read<AuthViewModel>();
      await authViewModel.logout();
      
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Проверка интернет-магазинов',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          Consumer<AuthViewModel>(
            builder: (context, authViewModel, child) {
              final user = authViewModel.currentUser;
              if (user == null) return const SizedBox.shrink();
              
              return PopupMenuButton<String>(
                icon: CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onSelected: (value) async {
                  if (value == 'logout') {
                    await _handleLogout();
                  } else if (value == 'billing') {
                    if (!mounted) return;
                    context.push('/subscription');
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    enabled: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          user.email,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'billing',
                    child: Row(
                      children: [
                        Icon(Icons.credit_card, color: Colors.black87),
                        SizedBox(width: 8),
                        Text('Биллинг'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Выйти',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppConstants.primaryGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppConstants.backgroundGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.padding * 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Icon with Animation
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: AppConstants.primaryGradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppConstants.primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              size: AppConstants.headerIconSize,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppConstants.spacing * 3),

                    // Title
                    Text(
                      'Проверьте надёжность сайта',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.spacing),

                    Text(
                      'Введите URL для анализа безопасности интернет-магазина',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.spacing * 3),

                    // Input Card with Shadow
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        boxShadow: [
                          BoxShadow(
                            color: AppConstants.primaryColor.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Card(
                        elevation: 0,
                        color: AppConstants.cardBackgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppConstants.padding * 2),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _urlController,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Введите URL сайта',
                                    hintStyle: TextStyle(
                                      color: Colors.grey[400],
                                    ),
                                    prefixIcon: Icon(
                                      Icons.link_rounded,
                                      color: AppConstants.primaryColor,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.borderRadius / 2,
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.borderRadius / 2,
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.borderRadius / 2,
                                      ),
                                      borderSide: BorderSide(
                                        color: AppConstants.primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[50],
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 20,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return AppConstants.emptyUrlError;
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (_) => _handleCheck(),
                                ),
                                const SizedBox(height: AppConstants.spacing * 1.5),
                                // Provider & Model selectors
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        value: _selectedProvider,
                                        items: _providers
                                            .map((p) => DropdownMenuItem(
                                                  value: p,
                                                  child: Text(p.toUpperCase()),
                                                ))
                                            .toList(),
                                        onChanged: (val) {
                                          if (val == null) return;
                                          setState(() {
                                            _selectedProvider = val;
                                            // reset model to default per provider
                                            if (_selectedProvider == 'groq') {
                                              _selectedModel = _groqModels.first['value']!;
                                            } else {
                                              _selectedModel = _openRouterModels.first['value']!;
                                            }
                                          });
                                        },
                                        decoration: const InputDecoration(
                                          labelText: 'Провайдер',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 2,
                                      child: DropdownButtonFormField<String>(
                                        value: ((
                                          _selectedProvider == 'groq' ? _groqModels : _openRouterModels
                                        ).any((m) => m['value'] == _selectedModel))
                                            ? _selectedModel
                                            : null,
                                        items: (
                                          _selectedProvider == 'groq' ? _groqModels : _openRouterModels
                                        )
                                            .map((m) => DropdownMenuItem(
                                                  value: m['value']!,
                                                  child: Text(m['label']!),
                                                ))
                                            .toList(),
                                        onChanged: (val) {
                                          if (val == null) return;
                                          setState(() {
                                            _selectedModel = val;
                                          });
                                        },
                                        decoration: const InputDecoration(
                                          labelText: 'Модель',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppConstants.spacing * 1.5),
                                Consumer<TrustScoreViewModel>(
                                  builder: (context, viewModel, child) {
                                    return SizedBox(
                                      width: double.infinity,
                                      height: 56,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: viewModel.isLoading
                                                ? [Colors.grey, Colors.grey]
                                                : AppConstants.primaryGradient,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.borderRadius / 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppConstants.primaryColor.withValues(alpha: 0.3),
                                              blurRadius: 12,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton.icon(
                                          onPressed: viewModel.isLoading
                                              ? null
                                              : () => _handleCheck(),
                                          icon: viewModel.isLoading
                                              ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                              : const Icon(
                                            Icons.search_rounded,
                                            size: 24,
                                          ),
                                          label: Text(
                                            viewModel.isLoading
                                                ? 'Анализируем сайт...'
                                                : AppConstants.checkButton,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            foregroundColor: Colors.white,
                                            shadowColor: Colors.transparent,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(
                                                AppConstants.borderRadius / 2,
                                              ),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing * 3),

                    // Result Section
                    Consumer<TrustScoreViewModel>(
                      builder: (context, viewModel, child) {
                        if (viewModel.isLoading) {
                          return Center(
                            child: Column(
                              children: [
                                SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 4,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppConstants.primaryColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spacing * 2),
                                const Text(
                                  'Анализируем сайт...',
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        if (viewModel.hasResult && viewModel.result != null) {
                          return ResultCard(result: viewModel.result!);
                        }

                        return const SizedBox.shrink();
                      },
                    ),

                    // Groq integrated via provider/model selection above; no separate chat UI
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
