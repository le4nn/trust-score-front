import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

/// Terms of Service screen
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF8B5CF6)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Условия использования',
          style: TextStyle(
            color: Color(0xFF8B5CF6),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ResponsiveBuilder(
        builder: (context, sizingInformation) {
          final isMobile = sizingInformation.isMobile;
          final isTablet = sizingInformation.isTablet;

          double horizontalPadding = isMobile ? 24.0 : (isTablet ? 80.0 : 120.0);
          double maxWidth = isMobile ? double.infinity : 800;

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 24 : 32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Icon
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
                              ),
                            ),
                            child: const Icon(
                              Icons.description_outlined,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Title
                        Center(
                          child: Text(
                            'Условия использования',
                            style: TextStyle(
                              fontSize: isMobile ? 24 : 28,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        Center(
                          child: Text(
                            'Последнее обновление: ${DateTime.now().day}.${DateTime.now().month}.${DateTime.now().year}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Content
                        _buildSection(
                          '1. Принятие условий',
                          'Используя сервис Trust Score, вы соглашаетесь с настоящими условиями использования. Если вы не согласны с какими-либо условиями, пожалуйста, не используйте наш сервис.',
                          isMobile,
                        ),
                        _buildSection(
                          '2. Описание сервиса',
                          'Trust Score - это платформа для проверки надежности интернет-магазинов с использованием технологий искусственного интеллекта и машинного обучения. Мы анализируем различные параметры сайтов и предоставляем оценку их безопасности.',
                          isMobile,
                        ),
                        _buildSection(
                          '3. Учетная запись пользователя',
                          'Для использования сервиса необходимо создать учетную запись. Вы несете ответственность за сохранность своего пароля и всех действий, совершенных под вашей учетной записью.',
                          isMobile,
                        ),
                        _buildSection(
                          '4. Использование сервиса',
                          'Вы соглашаетесь использовать сервис только в законных целях. Запрещается:\n• Использовать сервис для мошеннических действий\n• Пытаться получить несанкционированный доступ к системе\n• Распространять вредоносное ПО\n• Нарушать права других пользователей',
                          isMobile,
                        ),
                        _buildSection(
                          '5. Точность информации',
                          'Мы стремимся предоставлять точную информацию, однако не гарантируем 100% точность оценок. Результаты анализа носят рекомендательный характер и не должны быть единственным основанием для принятия решений.',
                          isMobile,
                        ),
                        _buildSection(
                          '6. Интеллектуальная собственность',
                          'Все материалы, включая дизайн, логотипы, алгоритмы и контент, являются собственностью Trust Score и защищены законами об авторском праве.',
                          isMobile,
                        ),
                        _buildSection(
                          '7. Ограничение ответственности',
                          'Trust Score не несет ответственности за любые прямые или косвенные убытки, возникшие в результате использования или невозможности использования сервиса.',
                          isMobile,
                        ),
                        _buildSection(
                          '8. Изменение условий',
                          'Мы оставляем за собой право изменять настоящие условия в любое время. Продолжение использования сервиса после внесения изменений означает ваше согласие с новыми условиями.',
                          isMobile,
                        ),
                        _buildSection(
                          '9. Контактная информация',
                          'По всем вопросам, связанным с условиями использования, вы можете связаться с нами по адресу: support@trustscore.com',
                          isMobile,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, String content, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF8B5CF6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: isMobile ? 14 : 15,
              color: const Color(0xFF4B5563),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
