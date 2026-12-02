import 'dart:async';

import 'package:clerk_auth/clerk_auth.dart';
import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' show Response;

import '../../test_helpers.dart';

void main() {
  test('slow client and environment responses can initialize a fresh client',
      () {
    fakeAsync((clock) {
      final http = _DelayedService(const Duration(seconds: 2));
      final auth = _auth(http);
      unawaited(auth.initialize());
      clock.elapse(const Duration(seconds: 4));
      expect(auth.client.isNotEmpty, isTrue);
      expect(auth.isNotAvailable, isFalse);
      auth.terminate();
    });
  });

  test('a background retry can take longer than the retry interval', () {
    fakeAsync((clock) {
      final http = _DelayedService(const Duration(seconds: 12))
        ..isOffline = true;
      final auth = _auth(http);
      unawaited(auth.initialize());
      clock.flushMicrotasks();
      expect(auth.isNotAvailable, isTrue);
      http.isOffline = false;
      clock.elapse(const Duration(seconds: 34)); // retry + two requests
      expect(http.calls, hasLength(2));
      expect(auth.isNotAvailable, isFalse);
      auth.terminate();
    });
  });
}

Auth _auth(_DelayedService http) => Auth(
      config: TestAuthConfig(
        publishableKey: TestAuthConfig.kPublishableKey,
        httpService: http,
        startupRequestTimeout: const Duration(seconds: 15),
      ),
    );

class _DelayedService extends MockHttpService {
  _DelayedService(this.delay) {
    addClientResponse();
    addEnvironmentResponse();
  }

  final Duration delay;

  @override
  Future<Response> send(HttpMethod method, Uri uri,
      {Map<String, String>? headers,
      Map<String, dynamic>? params,
      String? body}) async {
    final response = await super
        .send(method, uri, headers: headers, params: params, body: body);
    await Future<void>.delayed(delay);
    return response;
  }
}
