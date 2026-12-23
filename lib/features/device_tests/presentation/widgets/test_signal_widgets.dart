import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_test_tokens.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_permission_dialog.dart';
import '../../../../core/widgets/app_row_divider.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/signal_access.dart';
import '../device_tests_strings.dart';
import 'test_actions.dart';

/// Which permission a signal test asks for, to pick the dialog's copy.
enum SignalPermissionKind { location, phone, nearbyDevices }

/// True when [access] means the test cannot run until the person acts.
bool signalNeedsPermission(SignalAccess access) =>
    access == SignalAccess.denied || access == SignalAccess.blocked;

/// The app's own permission dialog, then [onAllowed] (which makes the bloc
/// show the system prompt). A refusal for good has no dialog to show: only
/// [onSettings] helps.
Future<void> askSignalPermission(
  BuildContext context, {
  required SignalAccess access,
  required SignalPermissionKind kind,
  required VoidCallback onAllowed,
  required VoidCallback onSettings,
}) async {
  if (access == SignalAccess.blocked) return onSettings();
  if (access != SignalAccess.denied) return;
  final s = DeviceTestsStrings.of(context);
  final allowed = await showAppPermissionDialog(
    context,
    icon: switch (kind) {
      SignalPermissionKind.location => Icons.location_on,
      SignalPermissionKind.phone => Icons.phone,
      SignalPermissionKind.nearbyDevices => Icons.bluetooth_searching,
    },
    title: switch (kind) {
      SignalPermissionKind.location => s.locationPermissionTitle,
      SignalPermissionKind.phone => s.phonePermissionTitle,
      SignalPermissionKind.nearbyDevices => s.nearbyPermissionTitle,
    },
    body: switch (kind) {
      SignalPermissionKind.location => s.locationPermissionBody,
      SignalPermissionKind.phone => s.phonePermissionBody,
      SignalPermissionKind.nearbyDevices => s.nearbyPermissionBody,
    },
    allowLabel: s.permissionAllow,
    notNowLabel: s.permissionNotNow,
  );
  if (allowed ?? false) onAllowed();
}

/// The main button of a signal test while its permission is missing:
/// "Permitir", or "Abrir configurações" after a refusal for good.
TestActionButton signalPermissionButton(
  BuildContext context, {
  Key? key,
  required SignalAccess access,
  required SignalPermissionKind kind,
  required VoidCallback onAllowed,
  required VoidCallback onSettings,
}) {
  final s = DeviceTestsStrings.of(context);
  return TestActionButton(
    key: key,
    label: access == SignalAccess.blocked
        ? s.permissionOpenSettings
        : s.permissionAllow,
    style: TestActionStyle.primary,
    onPressed: () => askSignalPermission(
      context,
      access: access,
      kind: kind,
      onAllowed: onAllowed,
      onSettings: onSettings,
    ),
  );
}

/// One line of [TestResultsCard]: a [name], what is known about it in
/// [detail] and a status pill.
class TestResultItem {
  const TestResultItem({
    required this.name,
    required this.detail,
    required this.pill,
    this.tone = AppTone.neutral,
  });

  final String name;
  final String detail;
  final String pill;
  final AppTone tone;
}

/// The "Resultados" card of the Wi-Fi test: a name over its detail on the
/// left, a pill on the right, a hairline between lines.
class TestResultsCard extends StatelessWidget {
  const TestResultsCard({super.key, required this.title, required this.items});

  final String title;
  final List<TestResultItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionOverline(title),
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const AppRowDivider(),
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTestText.detectName.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          item.detail,
                          style: AppTestText.visualLabel.copyWith(
                            color: c.textMuted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  AppStatusPill(label: item.pill, tone: item.tone),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The "Chips" card of the SIM test: an overline over label / value lines
/// (the label muted, the value bold), a hairline between them.
class TestKeyValueCard extends StatelessWidget {
  const TestKeyValueCard({super.key, required this.title, required this.rows});

  final String title;
  final List<(String label, String value)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      radius: AppRadius.brX2l,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionOverline(title),
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const AppRowDivider(),
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.$1,
                    style: AppTestText.detectState.copyWith(color: c.textMuted),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      row.$2,
                      textAlign: TextAlign.end,
                      style: AppTestText.detectState.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
