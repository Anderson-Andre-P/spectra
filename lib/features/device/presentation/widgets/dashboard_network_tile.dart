import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_signal_bars.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/section_bloc.dart';
import '../../domain/entities/network_info.dart';
import '../device_strings.dart';
import '../pages/network_tab.dart';

/// The Home's network tile: the connection in words ("Wi-Fi", "5G",
/// "Offline") with its signal as bars, and under them the band, the
/// strength and how good it is. Reads the [SectionBloc] of [NetworkInfo]
/// above it, and pauses it while the Home is not seen. A reading the phone
/// hides stays a dash.
class DashboardNetworkTile extends StatelessWidget {
  const DashboardNetworkTile({super.key, this.onTap});

  final VoidCallback? onTap;

  static const barsKey = ValueKey('dashboard-network-bars');

  /// What the tile says for [network]: the name of the link, how many bars
  /// of signal it has (0 to 4) and the detail line; `null` parts are left
  /// out.
  static ({String name, int bars, String? detail}) describe(
    DeviceStrings s,
    NetworkInfo? network,
  ) {
    final wifi = network?.wifi;
    final cell = network?.cellular;
    if (wifi != null) {
      final freq = wifi.frequencyMhz;
      final dbm = wifi.rssiDbm;
      return (
        name: s.wifi,
        bars: NetworkTab.signalBars(wifi.signalLevel),
        detail: [
          if (freq != null) '${formatDecimal(freq / 1000, digits: 0)} GHz',
          if (dbm != null) '$dbm dBm',
          if (wifi.signalLevel != null)
            NetworkTab.signalLabel(s, wifi.signalLevel),
        ].join(' · '),
      );
    }
    if (cell != null && (cell.technology != null || cell.carrier != null)) {
      final dbm = cell.signalDbm;
      return (
        name: cell.technology?.toUpperCase() ?? s.cellular,
        // The mobile level is not rated by the phone: no bars to light.
        bars: 0,
        detail: [?cell.carrier, if (dbm != null) '$dbm dBm'].join(' · '),
      );
    }
    return (
      name: network == null ? DeviceStrings.unavailable : s.notConnected,
      bars: 0,
      detail: null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final c = context.colors;
    return AppVisibilityListener(
      onVisibilityChanged: (visible) => context
          .read<SectionBloc<NetworkInfo>>()
          .add(visible ? const SectionResumed() : const SectionPaused()),
      child: BlocBuilder<SectionBloc<NetworkInfo>, SectionState<NetworkInfo>>(
        builder: (context, state) {
          final link = describe(s, state.data);
          return _Frame(
            onTap: onTap,
            semanticLabel: [
              s.network,
              link.name,
              ?link.detail,
            ].where((t) => t.isNotEmpty).join(', '),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.network.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tileLabel.copyWith(color: c.textMuted),
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          link.name,
                          maxLines: 1,
                          style: AppTypography.dashboardValue.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.xs),
                      child: AppSignalBars(
                        key: barsKey,
                        level: link.bars,
                        accent: AppAccent.blue,
                      ),
                    ),
                  ],
                ),
                if (link.detail case final detail? when detail.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.chartCaption.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The card around a tile of the Home that has a body of its own.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.child,
    required this.semanticLabel,
    required this.onTap,
  });

  final Widget child;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = Padding(padding: EdgeInsets.all(AppSpacing.lg), child: child);
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brXl,
          boxShadow: context.shadows.elev1,
        ),
        child: Material(
          color: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.brXl,
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? body : InkWell(onTap: onTap, child: body),
        ),
      ),
    );
  }
}
