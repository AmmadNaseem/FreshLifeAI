class Assessment {
  final Map<String, dynamic> data;

  const Assessment(this.data);

  String get status => data['status'] as String;
  String get id => data['id'] as String;
  Map<String, dynamic>? get prediction =>
      data['prediction'] as Map<String, dynamic>?;
  String get produce => prediction?['produce'] as String? ?? 'Image assessment';
  String get freshness =>
      prediction?['freshness'] as String? ?? 'No prediction';
  double get confidence => (prediction?['confidence'] as num? ?? 0).toDouble();
  String? get storage =>
      (data['storage'] as Map<String, dynamic>?)?['advice'] as String?;
  List<String> get notes =>
      (data['notes'] as List<dynamic>? ?? []).cast<String>();
  List<String> get stages =>
      (data['stages'] as List<dynamic>? ?? []).cast<String>();
  Map<String, dynamic> get quality =>
      data['quality'] as Map<String, dynamic>? ?? {};
  Map<String, dynamic> get indicators =>
      data['indicators'] as Map<String, dynamic>? ?? {};
  Map<String, dynamic>? get plan => data['plan'] as Map<String, dynamic>?;
  String get planner => plan?['provider'] as String? ?? 'rules';
  Map<String, dynamic>? get explanation =>
      data['explanation'] as Map<String, dynamic>?;
  String? get explanationSummary => explanation?['summary'] as String?;
  String? get nextStep => explanation?['next_step'] as String?;
  String? get modelBasis => prediction?['basis'] as String?;
  List<DecisionCheck> get verificationChecks =>
      (explanation?['checks'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(DecisionCheck.fromJson)
          .toList();
  List<MapEntry<String, double>> get rankedAlternatives {
    final values = prediction?['alternatives'] as Map<String, dynamic>? ?? {};
    return values.entries
        .where((entry) => entry.value is num)
        .map((entry) => MapEntry(entry.key, (entry.value as num).toDouble()))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }
}

class DecisionCheck {
  final String title;
  final bool passed;
  final String detail;
  const DecisionCheck({
    required this.title,
    required this.passed,
    required this.detail,
  });

  factory DecisionCheck.fromJson(Map<String, dynamic> json) => DecisionCheck(
    title: json['title'] as String? ?? 'Verification check',
    passed: json['passed'] == true,
    detail: json['detail'] as String? ?? '',
  );
}
