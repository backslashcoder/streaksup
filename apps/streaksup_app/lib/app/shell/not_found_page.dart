import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/message_page.dart';

/// Shown for an address that leads nowhere.
class NotFoundPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MessagePage(
    title: context.l10n.notFoundTitle,
    body: context.l10n.notFoundBody,
    action: PrimaryButton(
      label: context.l10n.backToOverview,
      onTap: () => context.go(Routes.overview),
    ),
  );
}
