import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/entities/installed_app.dart';
import '../device_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

import 'package:material_ui/material_ui.dart';

/// The apps the user can launch.
class AppsTab extends StatelessWidget {
  const AppsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return SectionView<List<InstalledApp>>(
      builder: (context, apps, _) {
        if (apps.isEmpty) {
          return AppEmptyView(
            icon: Icons.apps,
            title: s.appsEmptyTitle,
            message: s.appsEmptyMessage,
          );
        }
        return TabList([
          for (final app in apps)
            AppCard(
              key: ValueKey(app.packageName),
              padding: EdgeInsets.zero,
              child: AppListTile(
                leading: _AppIcon(app),
                title: app.name,
                subtitle: s.appSubtitle(
                  app.versionName,
                  app.targetSdk,
                  app.sizeBytes == null ? null : formatBytes(app.sizeBytes!),
                ),
              ),
            ),
        ]);
      },
    );
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon(this.app);

  final InstalledApp app;

  @override
  Widget build(BuildContext context) {
    final png = app.iconPng;
    if (png == null) return const AppIconBox(icon: Icons.apps);
    return ClipRRect(
      borderRadius: AppRadius.brMd,
      child: Image.memory(
        png,
        width: AppSizes.iconBox,
        height: AppSizes.iconBox,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
    );
  }
}
