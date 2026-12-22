import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/appearance_section.dart';
import 'package:streaksup_app/app/shell/placeholder_page.dart';

/// The Profile tab until phase 6. The theme choice already works.
class ProfilePlaceholderPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: ProfileLocalizations.of(context).title,
      phase: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppearanceSection(),
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.xxl),
            // For developers, so not localized.
            SecondaryButton(
              label: 'Component gallery',
              icon: AppIcons.palette,
              onPressed: () => unawaited(context.push(Routes.gallery)),
            ),
          ],
        ],
      ),
    );
  }
}
