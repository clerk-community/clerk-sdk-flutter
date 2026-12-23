import 'dart:io';

import 'package:clerk_auth/clerk_auth.dart';
import 'package:clerk_flutter/src/utils/clerk_sdk_localization_ext.dart';
import 'package:clerk_flutter/src/widgets/control/clerk_auth.dart';
import 'package:clerk_flutter/src/widgets/ui/clerk_material_button.dart';
import 'package:clerk_flutter/src/widgets/ui/clerk_panel_header.dart';
import 'package:clerk_flutter/src/widgets/ui/clerk_text_form_field.dart';
import 'package:clerk_flutter/src/widgets/ui/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The [CreateOrganizationPanel] component is used to render an organization
/// creation UI that allows users to create brand new organizations within
/// your application.
///
@immutable
class CreateOrganizationPanel extends StatefulWidget {
  /// Constructs a const [CreateOrganizationPanel].
  const CreateOrganizationPanel({super.key, required this.onSubmit});

  /// The function to be called once editing of the
  /// org data has completed
  final Future<void> Function(String, String, File?) onSubmit;

  @override
  State<CreateOrganizationPanel> createState() =>
      _CreateOrganizationPanelState();
}

class _CreateOrganizationPanelState extends State<CreateOrganizationPanel> {
  late final _l10ns = ClerkAuth.localizationsOf(context);
  late final _slugFormatter = TextInputFormatter.withFunction(
    (_, value) => value.copyWith(text: _l10ns.grammar.toSlug(value.text)),
  );

  String _name = '';
  String _slug = '';

  String _generateSlug(String name) {
    name = name.orNullIfEmpty ?? _l10ns.myOrganization;
    return _l10ns.grammar.toSlug(name);
  }

  @override
  Widget build(BuildContext context) {
    final themeExtension = ClerkAuth.themeExtensionOf(context);
    return Center(
      child: Padding(
        padding: allPadding24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClerkPanelHeader(
              title: _l10ns.setUpYourOrganization,
              subtitle: _l10ns.enterYourOrganizationDetailsToContinue,
            ),
            ClerkTextFormField(
              label: _l10ns.name,
              initial: _name,
              hint: _l10ns.myOrganization,
              onChanged: (name) => setState(() => _name = name),
            ),
            verticalMargin16,
            ClerkTextFormField(
              label: _l10ns.slug,
              initial: _slug,
              hint: _generateSlug(_name),
              inputFormatter: _slugFormatter,
              onChanged: (slug) => _slug = slug,
            ),
            verticalMargin28,
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 150.0,
                child: ClerkMaterialButton(
                  onPressed: () => widget.onSubmit(_name, _slug, null),
                  label: Text(_l10ns.createOrganization),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
