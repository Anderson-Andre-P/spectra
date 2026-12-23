import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_donut_chart.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../domain/entities/installed_app.dart';
import '../device_strings.dart';
import '../system_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

/// The apps the user can launch: how many are the user's and the system's,
/// the largest ones, and the whole list.
class AppsTab extends StatelessWidget {
  const AppsTab({super.key});

  /// How many apps the "largest" card lists.
  static const largestCount = 5;

  /// The apps with a known size, biggest first, at most [largestCount].
  static List<InstalledApp> largest(List<InstalledApp> apps) =>
      ([
            for (final a in apps)
              if ((a.sizeBytes ?? 0) > 0) a,
          ]..sort((a, b) => b.sizeBytes!.compareTo(a.sizeBytes!)))
          .take(largestCount)
          .toList();

  static const _barAccents = [
    AppAccent.blue,
    AppAccent.red,
    AppAccent.emerald,
    AppAccent.amber,
    AppAccent.violet,
  ];

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final t = SystemStrings.of(context);
    return SectionView<List<InstalledApp>>(
      builder: (context, apps, _) {
        if (apps.isEmpty) {
          return AppEmptyView(
            icon: Icons.apps,
            title: s.appsEmptyTitle,
            message: s.appsEmptyMessage,
          );
        }
        final top = largest(apps);
        return TabList([
          _Summary(apps: apps),
          if (top.isNotEmpty)
            AppSectionCard(
              title: t.largestApps,
              trailing: t.bySize,
              children: [
                for (final (i, app) in top.indexed)
                  _LargestRow(
                    app: app,
                    share: app.sizeBytes! / top.first.sizeBytes!,
                    accent: _barAccents[i % _barAccents.length],
                  ),
              ],
            ),
          SectionOverline(t.allApps),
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

/// The donut of user against system apps, with its legend.
class _Summary extends StatelessWidget {
  const _Summary({required this.apps});

  final List<InstalledApp> apps;

  static String _share(int n, int total) => '${(n * 100 / total).round()}%';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = SystemStrings.of(context);
    final total = apps.length;
    final user = apps.where((a) => a.isSystem == false).length;
    final system = apps.where((a) => a.isSystem == true).length;
    final flutter = apps.where((a) => a.isFlutter == true).length;
    final flutterKnown = apps.any((a) => a.isFlutter != null);
    return AppSectionCard(
      title: t.installedApps,
      children: [
        Row(
          children: [
            AppDonutChart(
              size: AppSizes.donutApps,
              strokeWidth: AppSizes.donutAppsStroke,
              segments: [
                AppSegment(value: user.toDouble(), accent: AppAccent.blue),
                AppSegment(value: system.toDouble(), accent: AppAccent.slate),
              ],
              total: total.toDouble(),
              semanticLabel: '$total ${t.appsWord}',
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$total',
                    maxLines: 1,
                    style: AppTypography.donutValue.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    t.appsWord,
                    maxLines: 1,
                    style: AppTypography.chartCaption.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.mdPlus),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppLegendRow(
                    name: t.userApps,
                    value: '$user',
                    detail: _share(user, total),
                    accent: AppAccent.blue,
                  ),
                  SizedBox(height: AppSpacing.smPlus),
                  AppLegendRow(
                    name: t.systemApps,
                    value: '$system',
                    detail: _share(system, total),
                    accent: AppAccent.slate,
                  ),
                  if (flutterKnown) ...[
                    SizedBox(height: AppSpacing.smPlus),
                    AppLegendRow(
                      name: t.flutterApps,
                      value: '$flutter',
                      detail: _share(flutter, total),
                      accent: AppAccent.violet,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// An app of the largest list: icon, name, size and a bar against the
/// biggest one.
class _LargestRow extends StatelessWidget {
  const _LargestRow({
    required this.app,
    required this.share,
    required this.accent,
  });

  final InstalledApp app;
  final double share;
  final AppAccent accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        _AppIcon(app, accent: accent),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      app.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowTitle.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    formatBytes(app.sizeBytes!),
                    maxLines: 1,
                    style: AppTypography.chartCaption.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xsPlus),
              AppProgressBar(
                value: share,
                color: c.accent(accent),
                track: c.track,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon(this.app, {this.accent = AppAccent.blue});

  final InstalledApp app;
  final AppAccent accent;

  @override
  Widget build(BuildContext context) {
    final png = app.iconPng;
    if (png == null) {
      final c = context.colors;
      return DecoratedBox(
        decoration: BoxDecoration(
          color: c.accentTint(accent),
          borderRadius: AppRadius.brMdPlus,
        ),
        child: SizedBox.square(
          dimension: AppSizes.iconBox,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.accent(accent),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(dimension: AppSizes.radioDot),
            ),
          ),
        ),
      );
    }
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
