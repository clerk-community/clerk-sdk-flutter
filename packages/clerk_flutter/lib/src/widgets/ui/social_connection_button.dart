import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/src/widgets/control/clerk_auth.dart';
import 'package:clerk_flutter/src/widgets/ui/clerk_cached_image.dart';
import 'package:clerk_flutter/src/widgets/ui/common.dart';
import 'package:flutter/material.dart';

/// should we invert the logo for dark mode?
extension on clerk.SocialConnection {
  bool get invertLogoForDarkMode => const [
        clerk.Strategy.oauthApple,
        clerk.Strategy.oauthGithub,
        clerk.Strategy.oauthX,
        clerk.Strategy.oauthTiktok,
        clerk.Strategy.oauthNotion,
        clerk.Strategy.oauthVercel,
      ].contains(strategy);
}

/// The [SocialConnectionButton] is to be used with the authentication flow when working with
/// a an oAuth provider. When there is sufficient space, an [Icon] and [Text] description of
/// the provider. Else, just the [Icon].
///
@immutable
class SocialConnectionButton extends StatelessWidget {
  /// Constructs a new [SocialConnectionButton].
  const SocialConnectionButton({
    super.key,
    required this.connection,
    required this.onPressed,
  });

  /// Function to call when a strategy chosen
  final VoidCallback? onPressed;

  /// The oAuth provider this button represents.
  final clerk.SocialConnection connection;

  @override
  Widget build(BuildContext context) {
    final themeExtension = ClerkAuth.themeExtensionOf(context);
    return SizedBox(
      height: 48,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: onPressed == null ? 0.5 : 1.0,
        child: MaterialButton(
          onPressed: onPressed,
          minWidth: 72,
          elevation: 0,
          highlightElevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          color: themeExtension.colors.altBackground,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius12,
            side: BorderSide(color: themeExtension.colors.borderSide),
          ),
          textColor: themeExtension.colors.lightweightText,
          child: connection.logoUrl.isNotEmpty
              ? ClerkCachedImage(
                  connection.logoUrl,
                  invertColors: connection.invertLogoForDarkMode &&
                      themeExtension.brightness == Brightness.dark,
                  width: 20,
                )
              : Text(
                  connection.name.initials,
                  textAlign: TextAlign.center,
                  style: themeExtension.styles.heading.copyWith(
                    height: 1.0,
                    fontSize: 16,
                  ),
                  textScaler: TextScaler.noScaling,
                ),
        ),
      ),
    );
  }
}
