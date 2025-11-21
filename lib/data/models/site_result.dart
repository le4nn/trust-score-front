/// Model class representing the analysis result of a website
class SiteResult {
  final double trustScore;
  final double mlScore;
  final double finalScore;
  final String reason;
  final bool available;

  SiteResult({
    required this.trustScore,
    required this.mlScore,
    required this.finalScore,
    required this.reason,
    required this.available,
  });

  /// Factory constructor to create SiteResult from JSON
  factory SiteResult.fromJson(Map<String, dynamic> json) {
    return SiteResult(
      trustScore: (json['trust_score'] as num).toDouble(),
      mlScore: (json['ml_score'] as num).toDouble(),
      finalScore: (json['final_score'] as num).toDouble(),
      reason: json['reason'] as String,
      available: json['available'] as bool? ?? true,
    );
  }

  /// Convert SiteResult to JSON
  Map<String, dynamic> toJson() {
    return {
      'trust_score': trustScore,
      'ml_score': mlScore,
      'final_score': finalScore,
      'reason': reason,
      'available': available,
    };
  }

  @override
  String toString() {
    return 'SiteResult(trustScore: $trustScore, mlScore: $mlScore, finalScore: $finalScore, reason: $reason, available: $available)';
  }
}
