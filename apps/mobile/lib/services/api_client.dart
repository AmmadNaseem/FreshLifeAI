import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../models/assessment.dart';
import '../core/config/app_config.dart';

class ApiFailure implements Exception {
  final String message;

  /// True when the server rejected the photo because it is not a fruit or vegetable.
  final bool notProduce;
  const ApiFailure(this.message, {this.notProduce = false});
  @override
  String toString() => message;
}

class ApiClient {
  static const hotspotBaseUrl = AppConfig.apiBaseUrl;
  static const defaultBaseUrl = AppConfig.apiBaseUrl;
  final http.Client _client;
  final Duration timeout;
  String _baseUrl;

  ApiClient({
    http.Client? client,
    String baseUrl = defaultBaseUrl,
    this.timeout = AppConfig.requestTimeout,
  }) : _client = client ?? http.Client(),
       _baseUrl = normalizeUrl(baseUrl);

  String get baseUrl => _baseUrl;
  void setBaseUrl(String value) => _baseUrl = normalizeUrl(value);

  static String normalizeUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw const ApiFailure(
        'Enter an http:// or https:// server address, without /api or credentials.',
      );
    }
    return uri.replace(path: '').toString();
  }

  Future<T> _connected<T>(Future<T> Function() operation) async {
    try {
      return await operation().timeout(timeout);
    } on TimeoutException {
      throw ApiFailure(
        'The request to $baseUrl timed out. Check that the API is running and the device can reach it.',
      );
    } on http.ClientException {
      throw ApiFailure(
        'Cannot reach $baseUrl. Join the laptop hotspot and check Server connection in Settings.',
      );
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw ApiFailure(
        'The server returned an unreadable response (HTTP ${response.statusCode}). Check the server address.',
      );
    }
    if (body is! Map<String, dynamic>) {
      throw const ApiFailure(
        'The server returned an unexpected response. Check the server address.',
      );
    }
    if (response.statusCode != 200) {
      throw ApiFailure(
        body['detail'] is String
            ? body['detail'] as String
            : 'The image could not be processed (HTTP ${response.statusCode}). Please try another photo.',
        notProduce: response.headers['x-freshlife-error'] == 'not_produce',
      );
    }
    return body;
  }

  Future<Map<String, dynamic>> health() => _connected(() async {
    final response = await _client.get(Uri.parse('$baseUrl/api/v1/health'));
    final result = _decode(response);
    if (result['status'] != 'ok' || result['model_ready'] is! bool) {
      throw const ApiFailure('This address is not a compatible FreshLife API.');
    }
    return result;
  });

  Future<Map<String, dynamic>> _upload(
    String endpoint,
    Map<String, XFile> files,
  ) => _connected(() async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/v1/$endpoint'),
    );
    for (final entry in files.entries) {
      final bytes = await entry.value.readAsBytes();
      if (bytes.isEmpty || bytes.length > AppConfig.maxUploadBytes) {
        throw ApiFailure(
          'Choose a nonempty image under ${(AppConfig.maxUploadBytes / 1048576).toStringAsFixed(1)} MB.',
        );
      }
      request.files.add(
        http.MultipartFile.fromBytes(
          entry.key,
          bytes,
          filename: entry.value.name,
        ),
      );
    }
    return _decode(await http.Response.fromStream(await _client.send(request)));
  });

  Future<Assessment> assess(XFile image) async =>
      Assessment(await _upload('assessments', {'file': image}));
  Future<Map<String, dynamic>> inspect(XFile image) =>
      _upload('inspections', {'file': image});
  Future<Map<String, dynamic>> courseLab(XFile first, XFile? second) =>
      _upload('course-lab', {'file': first, 'second': ?second});
  Future<Map<String, dynamic>> compare(XFile first, XFile second) =>
      _upload('comparisons', {'first': first, 'second': second});
  void close() => _client.close();
}
