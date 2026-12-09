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
}
