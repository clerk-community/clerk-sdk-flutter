import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:clerk_flutter/src/widgets/ui/social_connection_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/test_support.dart';

void main() {
  group('SocialConnectionButton', () {
    late ClerkAuthState authState;

    setUp(() async {
      authState = await createSignedOutAuthState();
    });

    tearDown(() {
      authState.terminate();
    });

    testWidgets('renders with social connection', (tester) async {
      const connection = clerk.SocialConnection(
        strategy: clerk.Strategy.oauthGoogle,
        name: 'Google',
        logoUrl: 'https://example.com/google.png',
      );

      await tester.pumpWidget(
        TestClerkAuthWrapper(
          authState: authState,
          child: SocialConnectionButton(
            connection: connection,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MaterialButton), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var pressed = false;
      const connection = clerk.SocialConnection(
        strategy: clerk.Strategy.oauthGoogle,
        name: 'Google',
        logoUrl: 'https://example.com/google.png',
      );

      await tester.pumpWidget(
        TestClerkAuthWrapper(
          authState: authState,
          child: SocialConnectionButton(
            connection: connection,
            onPressed: () => pressed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(MaterialButton));
      await tester.pumpAndSettle();

      expect(pressed, isTrue);
    });

    testWidgets('shows reduced opacity when disabled', (tester) async {
      const connection = clerk.SocialConnection(
        strategy: clerk.Strategy.oauthGoogle,
        name: 'Google',
        logoUrl: 'https://example.com/google.png',
      );

      await tester.pumpWidget(
        TestClerkAuthWrapper(
          authState: authState,
          child: const SocialConnectionButton(
            connection: connection,
            onPressed: null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final opacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(opacity.opacity, 0.5);
    });

    testWidgets('shows full opacity when enabled', (tester) async {
      const connection = clerk.SocialConnection(
        strategy: clerk.Strategy.oauthGoogle,
        name: 'Google',
        logoUrl: 'https://example.com/google.png',
      );

      await tester.pumpWidget(
        TestClerkAuthWrapper(
          authState: authState,
          child: SocialConnectionButton(
            connection: connection,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final opacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(opacity.opacity, 1.0);
    });

    testWidgets('renders initials when logoUrl is empty', (tester) async {
      const connection = clerk.SocialConnection(
        strategy: clerk.Strategy.oauthGoogle,
        name: 'Google',
        logoUrl: '',
      );

      await tester.pumpWidget(
        TestClerkAuthWrapper(
          authState: authState,
          child: SocialConnectionButton(
            connection: connection,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('G'), findsOneWidget);
    });

    testWidgets('has accessible touch-target height', (tester) async {
      const connection = clerk.SocialConnection(
        strategy: clerk.Strategy.oauthGoogle,
        name: 'Google',
        logoUrl: 'https://example.com/google.png',
      );

      await tester.pumpWidget(
        TestClerkAuthWrapper(
          authState: authState,
          child: SocialConnectionButton(
            connection: connection,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sizedBoxes = tester.widgetList<SizedBox>(find.byType(SizedBox));
      expect(sizedBoxes.any((box) => box.height == 48), isTrue);
    });
  });
}
