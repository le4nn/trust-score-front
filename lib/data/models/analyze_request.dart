/// Model class for analyze request
class AnalyzeRequest {
  final String url;
  final String? provider;
  final String? model;

  AnalyzeRequest({required this.url, this.provider, this.model});

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'url': url,
    };
    if (provider != null && provider!.isNotEmpty) {
      map['provider'] = provider;
    }
    if (model != null && model!.isNotEmpty) {
      map['model'] = model;
    }
    return map;
  }
}
