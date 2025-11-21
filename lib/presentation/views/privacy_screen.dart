import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

/// Privacy Policy screen
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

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
          'Политика конфиденциальности',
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
                              Icons.privacy_tip_outlined,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Title
                        Center(
                          child: Text(
                            'Политика конфиденциальности',
                            style: TextStyle(
                              fontSize: isMobile ? 24 : 28,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F2937),
                            ),
                            textAlign: TextAlign.center,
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
                          '1. Введение',
                          'Trust Score уважает вашу конфиденциальность и стремится защитить ваши персональные данные. Настоящая политика конфиденциальности объясняет, как мы собираем, используем и защищаем вашу информацию.',
                          isMobile,
                        ),
                        _buildSection(
                          '2. Собираемая информация',
                          'Мы собираем следующую информацию:\n• Имя и email адрес при регистрации\n• Информацию о проверенных сайтах\n• Данные об использовании сервиса\n• Технические данные (IP-адрес, тип браузера, устройство)',
                          isMobile,
                        ),
                        _buildSection(
                          '3. Использование информации',
                          'Мы используем собранную информацию для:\n• Предоставления и улучшения наших услуг\n• Персонализации пользовательского опыта\n• Отправки важных уведомлений\n• Анализа и улучшения работы сервиса\n• Обеспечения безопасности платформы',
                          isMobile,
                        ),
                        _buildSection(
                          '4. Защита данных',
                          'Мы применяем современные технологии безопасности для защиты ваших данных:\n• Шифрование данных при передаче (SSL/TLS)\n• Безопасное хранение паролей (bcrypt)\n• Регулярные проверки безопасности\n• Ограниченный доступ к персональным данным',
                          isMobile,
                        ),
                        _buildSection(
                          '5. Передача данных третьим лицам',
                          'Мы не продаем и не передаем ваши персональные данные третьим лицам, за исключением случаев:\n• Когда это требуется по закону\n• Для предоставления наших услуг (например, хостинг)\n• С вашего явного согласия',
                          isMobile,
                        ),
                        _buildSection(
                          '6. Cookies и технологии отслеживания',
                          'Мы используем cookies для улучшения работы сайта и анализа использования. Вы можете настроить использование cookies в настройках вашего браузера.',
                          isMobile,
                        ),
                        _buildSection(
                          '7. Ваши права',
                          'Вы имеете право:\n• Получить доступ к своим персональным данным\n• Исправить неточные данные\n• Удалить свою учетную запись и данные\n• Отозвать согласие на обработку данных\n• Экспортировать свои данные',
                          isMobile,
                        ),
                        _buildSection(
                          '8. Хранение данных',
                          'Мы храним ваши персональные данные только в течение необходимого срока для предоставления услуг или в соответствии с законодательством.',
                          isMobile,
                        ),
                        _buildSection(
                          '9. Изменения в политике',
                          'Мы можем обновлять настоящую политику конфиденциальности. О существенных изменениях мы уведомим вас по email или через уведомления в сервисе.',
                          isMobile,
                        ),
                        _buildSection(
                          '10. Контакты',
                          'Если у вас есть вопросы о нашей политике конфиденциальности, свяжитесь с нами:\nEmail: privacy@trustscore.com\nАдрес: Trust Score, Алматы, Казахстан',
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
