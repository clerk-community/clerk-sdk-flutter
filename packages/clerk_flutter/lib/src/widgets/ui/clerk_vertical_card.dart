import 'package:clerk_flutter/src/assets.dart';
import 'package:clerk_flutter/src/widgets/control/clerk_auth.dart';
import 'package:clerk_flutter/src/widgets/ui/clerk_divider.dart';
import 'package:clerk_flutter/src/widgets/ui/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The [ClerkVerticalCard] will provide a reusable frame for Clerk branded Widgets with a
/// vertical layout.
@immutable
class ClerkVerticalCard extends StatelessWidget {
  /// Constructs a new [ClerkVerticalCard].
  const ClerkVerticalCard({
    super.key,
    required this.topPortion,
    this.bottomPortion = emptyWidget,
  });

  /// Widget to be displayed in the elevated top card in the stack.
  final Widget topPortion;

  /// Widget to be displayed in the bottom card of the stack. Typically branding and a
  /// text based c.t.a.
  final Widget bottomPortion;

  @override
  Widget build(BuildContext context) {
    final authState = ClerkAuth.of(context, listen: false);
    final themeExtension = ClerkAuth.themeExtensionOf(context);
    final displayConfig = authState.env.display;
    final l10ns = displayConfig.showDevmodeWarning
        ? authState.localizationsOf(context)
        : null;
    final isDark = themeExtension.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius20,
        border: Border.all(color: themeExtension.colors.borderSide),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.08),
            offset: const Offset(0.0, 8.0),
            blurRadius: 20,
          ),
        ],
      ),
      child: Material(
        borderRadius: borderRadius20,
        clipBehavior: Clip.antiAlias,
        color: themeExtension.colors.background,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              topPortion,
              if (bottomPortion != emptyWidget) ...[
                verticalMargin16,
                const ClerkDivider(padding: EdgeInsets.zero),
                bottomPortion,
              ],
              if (displayConfig.branded) ...[
                verticalMargin8,
                Center(
                  child: SvgPicture.asset(
                    ClerkAssets.securedByClerkLogo,
                    package: 'clerk_flutter',
                    colorFilter: ColorFilter.mode(
                      themeExtension.colors.lightweightText
                          .withValues(alpha: 0.72),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                verticalMargin16,
              ],
              if (l10ns case final l10ns?) ...[
                if (displayConfig.branded == false) //
                  verticalMargin12,
                Center(
                  child: Text(
                    l10ns.developmentMode,
                    style: themeExtension.styles.heading
                        .copyWith(color: Colors.orange),
                  ),
                ),
                verticalMargin12,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
