import 'package:flutter/material.dart';
import '../../data/models/site_result.dart';
import '../../core/constants/app_constants.dart';

/// Widget to display the analysis result in a beautiful card
class ResultCard extends StatelessWidget {
  final SiteResult result;

  const ResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    if (!result.available) {
      return _buildUnavailableCard();
    }

    final statusColor = AppConstants.getScoreColor(result.finalScore);
    final statusText = AppConstants.getScoreStatus(result.finalScore);

    return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: Opacity(
              opacity: value,
              child: child,
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            boxShadow: [
              BoxShadow(
                color: statusColor.withValues(alpha: 0.2),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Card(
            elevation: 0,
            color: AppConstants.cardBackgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              side: BorderSide(color: statusColor, width: 3),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.padding * 2.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.padding * 2.5,
                        vertical: AppConstants.padding * 1.2,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            statusColor,
                            statusColor.withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadius * 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(result.finalScore),
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(width: AppConstants.spacing * 1.2),
                          Text(
                            statusText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacing * 2),

                  // Scores Section
                  _buildScoreRow(
                    context,
                    'Trust Score (AI)',
                    result.trustScore,
                    Icons.psychology,
                  ),
                  const SizedBox(height: AppConstants.spacing * 1.5),

                  _buildScoreRow(
                    context,
                    'ML Score',
                    result.mlScore,
                    Icons.smart_toy,
                  ),
                  const SizedBox(height: AppConstants.spacing * 1.5),

                  const Divider(thickness: 2),
                  const SizedBox(height: AppConstants.spacing * 1.5),

                  _buildScoreRow(
                    context,
                    'Итоговая оценка',
                    result.finalScore,
                    Icons.verified_user,
                    isHighlighted: true,
                  ),
                  const SizedBox(height: AppConstants.spacing * 2),

                  // Reason Section
                  Container(
                    padding: const EdgeInsets.all(AppConstants.padding * 2),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.grey[50]!,
                          Colors.grey[100]!,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        AppConstants.borderRadius,
                      ),
                      border: Border.all(
                        color: Colors.grey[200]!,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppConstants.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.comment_rounded,
                                color: AppConstants.primaryColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacing),
                            Text(
                              'Комментарий',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacing * 1.2),
                        Text(
                          result.reason,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            height: 1.6,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
    );
  }

  Widget _buildScoreRow(
      BuildContext context,
      String label,
      double score,
      IconData icon, {
        bool isHighlighted = false,
      }) {
    final scoreColor = AppConstants.getScoreColor(score);

    return Container(
      padding: const EdgeInsets.all(AppConstants.padding),
      decoration: BoxDecoration(
        color: isHighlighted
            ? scoreColor.withValues(alpha: 0.05)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius / 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? scoreColor.withValues(alpha: 0.15)
                  : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isHighlighted ? scoreColor : Colors.grey[700],
              size: isHighlighted ? 28 : 24,
            ),
          ),
          const SizedBox(width: AppConstants.spacing * 1.2),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isHighlighted ? 18 : 16,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: score),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.padding * 1.2,
                  vertical: AppConstants.padding * 0.8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      scoreColor.withValues(alpha: 0.15),
                      scoreColor.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadius / 1.5,
                  ),
                  border: Border.all(color: scoreColor, width: 2),
                ),
                child: Text(
                  '${value.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: isHighlighted ? 22 : 19,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                    letterSpacing: 0.5,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(double score) {
    if (score >= AppConstants.safeThreshold) {
      return Icons.check_circle;
    } else if (score >= AppConstants.mediumThreshold) {
      return Icons.warning;
    } else {
      return Icons.dangerous;
    }
  }

  Widget _buildUnavailableCard() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          color: AppConstants.cardBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            side: BorderSide(color: Colors.grey[400]!, width: 3),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.padding * 2.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Unavailable Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.padding * 2.5,
                    vertical: AppConstants.padding * 1.2,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.grey[700]!,
                        Colors.grey[600]!,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadius * 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_off_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(width: AppConstants.spacing * 1.2),
                      Text(
                        AppConstants.unavailableWebsite,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacing * 3),

                // Reason Section
                Container(
                  padding: const EdgeInsets.all(AppConstants.padding * 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.grey[50]!,
                        Colors.grey[100]!,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadius,
                    ),
                    border: Border.all(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.info_outline_rounded,
                              color: Colors.grey[700],
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacing),
                          Text(
                            'Информация',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing * 1.2),
                      Text(
                        result.reason,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                          height: 1.6,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
