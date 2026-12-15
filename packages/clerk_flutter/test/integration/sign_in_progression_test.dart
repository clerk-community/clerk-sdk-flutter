import 'dart:convert';

import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:clerk_flutter/src/widgets/authentication/clerk_sign_in_panel.dart';
import 'package:clerk_flutter/src/widgets/ui/closeable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Response;

import '../test_support/test_support.dart';

// The live API does not advance `client.updated_at` when a sign_in is
// created or progresses (see the recorded fixtures in
// packages/clerk_auth/test/_responses/clerk_auth/sign_in_test/, where the
// timestamp is identical on every response of every flow). These tests
// model that: every client the mock serves shares one `updated_at`, so any
// staleness heuristic keyed on the timestamp alone must not reject the
// progressed sign-in.
void main() {
  final sharedTimestamp = DateTime.now();

  const environment = clerk.Environment(
    config: clerk.Config(
      identificationStrategies: [
        clerk.Strategy.emailAddress,
      ],
      firstFactors: [
        clerk.Strategy.password,
        clerk.Strategy.emailCode,
      ],
    ),
  );

  clerk.Client initialClient() => createTestClient(
        sessions: [],
        updatedAt: sharedTimestamp,
        createdAt: sharedTimestamp,
      );

  clerk.Client progressedClient() => createTestClient(
        signIn: createTestSignIn(
          status: clerk.Status.needsFirstFactor,
          identifier: 'user@example.com',
          supportedFirstFactors: [
            createTestFactor(strategy: clerk.Strategy.password),
            createTestFactor(
              strategy: clerk.Strategy.emailCode,
              safeIdentifier: 'u***@example.com',
            ),
          ],
        ),
        updatedAt: sharedTimestamp,
        createdAt: sharedTimestamp,
      );

  group('Sign-in progression with constant client.updated_at', () {
    test(
      'attemptSignIn adopts the progressed sign-in '
      'even though updated_at has not advanced',
      () async {
        final authState = await createTestAuthState(
          config: TestClerkAuthConfig(
            httpService: _SignInFlowHttpService(
              initialClient: initialClient(),
              signInClient: progressedClient(),
              environment: environment,
            ),
          ),
        );

        expect(authState.signIn, isNull,
            reason: 'should start without a sign-in');

        // What ClerkSignInPanel._continue runs when "Continue" is tapped
        // on the identifier screen.
        await authState.attemptSignIn(
          strategy: clerk.Strategy.password,
          identifier: 'user@example.com',
        );

        expect(
          authState.signIn,
          isNotNull,
          reason: 'the created sign-in must be adopted even though the '
              'response client shares updated_at with the current client',
        );
        expect(authState.signIn?.status, clerk.Status.needsFirstFactor);

        authState.terminate();
      },
    );

    testWidgets(
      'tapping Continue on the identifier screen progresses to first factor',
      (tester) async {
        final authState = await createTestAuthState(
          config: TestClerkAuthConfig(
            httpService: _SignInFlowHttpService(
              initialClient: initialClient(),
              signInClient: progressedClient(),
              environment: environment,
            ),
          ),
        );

        await tester.pumpWidget(
          TestClerkAuthWrapper(
            authState: authState,
            child: const Scaffold(
              body: SingleChildScrollView(
                child: ClerkSignInPanel(),
              ),
            ),
          ),
        );
        await tester.pump();

        // Identifier screen: enter an email address and tap Continue
        await tester.enterText(
          find.byType(TextFormField).first,
          'user@example.com',
        );
        await tester.pump();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(
          authState.signIn?.status,
          clerk.Status.needsFirstFactor,
          reason: 'Continue must move the flow to the first-factor stage',
        );

        final identifierInput = tester.widget<Openable>(
          find.byKey(const Key('identifierInput')),
        );
        expect(
          identifierInput.closed,
          isTrue,
          reason: 'the identifier input must close once a sign-in exists',
        );

        authState.terminate();
      },
    );
  });

  group('Password sign-in', () {
    final password = find.byWidgetPredicate(
      (widget) => widget is EditableText && widget.obscureText,
    );
    final submit = find.text('Continue');

    Future<_SignInFlowHttpService> openPassword(
      WidgetTester tester, {
      bool resume = false,
    }) async {
      final service = _SignInFlowHttpService(
        initialClient: resume ? progressedClient() : initialClient(),
        signInClient: progressedClient(),
        environment: environment,
      );
      final auth = await createTestAuthState(
        config: TestClerkAuthConfig(httpService: service),
      );
      addTearDown(auth.terminate);
      await tester.pumpWidget(
        TestClerkAuthWrapper(
          authState: auth,
          child: const Scaffold(body: ClerkAuthentication()),
        ),
      );
      await tester.pumpAndSettle();
      if (!resume) {
        await tester.enterText(
          find.byType(TextFormField).first,
          'user@example.com',
        );
        await tester.pump();
        await tester.tap(submit);
        await tester.pumpAndSettle();
      }
      expect(password, findsOneWidget);
      return service;
    }

    testWidgets('a replacement password can be submitted after a rejection',
        (tester) async {
      final service = await openPassword(tester);
      await tester.enterText(password, 'first');
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(service.attempts, ['first']);

      await tester.enterText(password, 'replacement');
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(service.attempts, ['first', 'replacement']);
    });

    testWidgets('a resumed password step offers Continue when non-empty',
        (tester) async {
      await openPassword(tester, resume: true);
      expect(submit, findsNothing);
      final alternative = find.text('Email code to u***@example.com');
      expect(alternative.hitTestable(), findsOneWidget);
      await tester.enterText(password, 'example');
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget);
      expect(tester.getBottomLeft(submit).dy,
          lessThan(tester.getTopLeft(alternative).dy));
      await tester.enterText(password, '');
      await tester.pumpAndSettle();
      expect(submit, findsNothing);
    });

    testWidgets('keyboard submission still works on a resumed password step',
        (tester) async {
      final service = await openPassword(tester, resume: true);
      await tester.enterText(password, 'example');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(service.attempts, ['example']);
    });

    testWidgets('Continue stays above the keyboard on a short screen',
        (tester) async {
      const size = Size(320, 568);
      const keyboard = FakeViewPadding(bottom: 320);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final service = await openPassword(tester);
      await tester.showKeyboard(password);
      tester.view.viewInsets = keyboard;
      await tester.pumpAndSettle();
      await tester.enterText(password, 'example');
      await tester.pumpAndSettle();
      expect(password.hitTestable(), findsOneWidget);
      expect(submit.hitTestable(), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'Continue');
      expect(tester.getBottomLeft(button).dy,
          lessThanOrEqualTo(size.height - keyboard.bottom));
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(service.attempts, ['example']);
    });
  });
}

/// Serves a scripted sign-in flow: the initial client for `GET /client`,
/// and the progressed client for `POST /client/sign_ins` — both carrying
/// the same `updated_at`, as the live API does.
class _SignInFlowHttpService extends TestHttpService {
  _SignInFlowHttpService({
    required clerk.Client initialClient,
    required this.signInClient,
    required clerk.Environment environment,
  }) : super(client: initialClient, environment: environment);

  final clerk.Client signInClient;
  final attempts = <String>[];

  @override
  Future<Response> send(
    clerk.HttpMethod method,
    Uri uri, {
    Map<String, String>? headers,
    Map<String, dynamic>? params,
    String? body,
  }) {
    if (uri.path.contains('/sign_ins')) {
      final clientJson = signInClient.toJson();
      if (uri.path.endsWith('/attempt_first_factor') &&
          params?['password'] is String) {
        attempts.add(params!['password'] as String);
        if (attempts.length == 1) {
          return Future.value(
            Response(
              jsonEncode({
                'client': clientJson,
                'errors': [
                  {
                    'code': 'form_password_incorrect',
                    'message': 'Incorrect password',
                  },
                ],
              }),
              422,
            ),
          );
        }
      }
      return Future.value(
        Response(
          jsonEncode({
            'response': clientJson['sign_in'],
            'client': clientJson,
          }),
          200,
        ),
      );
    }
    return super
        .send(method, uri, headers: headers, params: params, body: body);
  }
}
