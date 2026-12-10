import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/app_config.dart';
import '../config/client_config.dart';
import '../config/client_config_repository.dart';

/// A failure the user can act on. [message] is ready to show in the UI.
class ApiFailure implements Exception {
  final String message;

  /// True when the server rejected the photo because it is not a fruit or vegetable.
  final bool notProduce;
  const ApiFailure(this.message, {this.notProduce = false});
  @override
  String toString() => message;
}

/// HTTP transport for the FreshLife API (`/api/v1`).
///
/// It knows the server address, timeouts, upload limits and error mapping,
/// and returns decoded JSON. Timeout and upload limit follow [ClientConfig]. Feature repositories turn that JSON into typed
/// models.
class ApiClient {
  static const defaultBaseUrl = AppConfig.apiBaseUrl;
  final http.Client _client;
  final Duration? _timeout;
  final ClientConfig Function() _config;
  String _baseUrl;

  /// [config] is read on every request, so runtime changes apply at once.
  /// [timeout], when given, replaces the configured request timeout.
  ApiClient({
    http.Client? client,
    String baseUrl = defaultBaseUrl,
    this._timeout,
    ClientConfig Function()? config,
  }) : _client = client ?? http.Client(),
       _baseUrl = normalizeUrl(baseUrl),
       _config = config ?? (() => ClientConfig.bootstrap);

  Duration get timeout => _timeout ?? _config().requestTimeout;
  int get maxUploadBytes => _config().maxUploadBytes;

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

  /// `GET /api/v1/<endpoint>`.
  Future<Map<String, dynamic>> getJson(String endpoint) => _connected(
    () async =>
        _decode(await _client.get(Uri.parse('$baseUrl/api/v1/$endpoint'))),
  );

  /// `POST /api/v1/<endpoint>` as multipart, one form field per entry of [files].
  Future<Map<String, dynamic>> upload(
    String endpoint,
    Map<String, XFile> files,
  ) => _connected(() async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/v1/$endpoint'),
    );
    for (final entry in files.entries) {
      final bytes = await entry.value.readAsBytes();
      if (bytes.isEmpty || bytes.length > maxUploadBytes) {
        throw ApiFailure(
          'Choose a nonempty image under ${(maxUploadBytes / 1048576).toStringAsFixed(1)} MB.',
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

  /// Parses a successful response into a typed model, turning a contract
  /// mismatch into an [ApiFailure] instead of a crash.
  static T parse<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    const failure = ApiFailure(
      'The server returned an unexpected response. Check the server address.',
    );
    try {
      return fromJson(json);
    } on TypeError {
      throw failure;
    } on FormatException {
      throw failure;
    }
  }

  void close() => _client.close();
}

/// The app-wide API client. Its address follows the saved server setting.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(config: () => ref.read(clientConfigProvider));
  ref.onDispose(client.close);
  return client;
});
