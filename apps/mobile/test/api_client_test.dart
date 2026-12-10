import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freshlife_mobile/core/network/api_client.dart';
import 'package:freshlife_mobile/features/assessment/data/assessment_repository.dart';
import 'package:freshlife_mobile/features/assessment/domain/assessment.dart';
import 'package:freshlife_mobile/features/connection/data/server_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  XFile image() => XFile.fromData(
    Uint8List.fromList(List<int>.filled(12, 7)),
    name: 'produce.jpg',
  );

  test('Server address is normalized and rejects paths or credentials', () {
    expect(
      ApiClient.normalizeUrl(' http://127.0.0.1:8000/ '),
      'http://127.0.0.1:8000',
    );
    for (final value in [
      'not a url',
      'http://localhost:8000/api',
      'https://user:example@localhost',
    ]) {
      expect(() => ApiClient.normalizeUrl(value), throwsA(isA<ApiFailure>()));
    }
  });

  test('Multipart assessment uses selected server and file field', () async {
    final client = ApiClient(
      baseUrl: 'http://192.168.1.7:8000',
      client: MockClient((request) async {
        expect(
          request.url.toString(),
          'http://192.168.1.7:8000/api/v1/assessments',
        );
        expect(request.method, 'POST');
        expect(
          request.headers['content-type'],
          contains('multipart/form-data'),
        );
        expect(request.body, contains('name="file"'));
        return http.Response(
          jsonEncode({
            'status': 'verified',
            'prediction': {'produce': 'Banana'},
          }),
          200,
        );
      }),
    );
    addTearDown(client.close);
    final result = await AssessmentRepository(client).assess(image());
    expect(result.status, AssessmentStatus.verified);
    expect(result.produce, 'Banana');
  });

  test(
    'Server validation detail is presented as an actionable error',
    () async {
      final client = ApiClient(
        client: MockClient(
          (request) async => http.Response(
            jsonEncode({'detail': 'Image could not be decoded safely.'}),
            422,
          ),
        ),
      );
      addTearDown(client.close);
      await expectLater(
        AssessmentRepository(client).assess(image()),
        throwsA(
          isA<ApiFailure>().having(
            (failure) => failure.message,
            'message',
            'Image could not be decoded safely.',
          ),
        ),
      );
    },
  );

  test('Non-produce photo is flagged so the app asks for a new photo', () async {
    const message =
        "Sorry, this doesn't look like a fruit or vegetable. Please upload a clear photo of a fruit or vegetable.";
    final client = ApiClient(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({'detail': message}),
          422,
          headers: {'x-freshlife-error': 'not_produce'},
        ),
      ),
    );
    addTearDown(client.close);
    await expectLater(
      AssessmentRepository(client).assess(image()),
      throwsA(
        isA<ApiFailure>()
            .having((failure) => failure.message, 'message', message)
            .having((failure) => failure.notProduce, 'notProduce', isTrue),
      ),
    );
  });

  test('Unreachable server identifies connection settings', () async {
    final client = ApiClient(
      client: MockClient(
        (request) async => throw http.ClientException('offline'),
      ),
    );
    addTearDown(client.close);
    await expectLater(
      AssessmentRepository(client).assess(image()),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          contains('Server connection'),
        ),
      ),
    );
  });

  test('Non-JSON server responses are controlled errors', () async {
    final client = ApiClient(
      client: MockClient(
        (request) async => http.Response('<html>Unavailable</html>', 503),
      ),
    );
    addTearDown(client.close);
    await expectLater(
      AssessmentRepository(client).assess(image()),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          contains('HTTP 503'),
        ),
      ),
    );
  });

  test('Empty images are rejected before sending a request', () async {
    var requests = 0;
    final client = ApiClient(
      client: MockClient((request) async {
        requests++;
        return http.Response('{}', 200);
      }),
    );
    addTearDown(client.close);
    await expectLater(
      AssessmentRepository(client)
          .assess(XFile.fromData(Uint8List(0), name: 'empty.jpg')),
      throwsA(isA<ApiFailure>()),
    );
    expect(requests, 0);
  });

  test('Request deadline produces a useful timeout', () async {
    final response = Completer<http.Response>();
    final client = ApiClient(
      timeout: const Duration(milliseconds: 1),
      client: MockClient((request) => response.future),
    );
    addTearDown(client.close);
    await expectLater(
      ServerRepository.checkHealth(client),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          contains('timed out'),
        ),
      ),
    );
    response.complete(http.Response('{}', 200));
  });
}
