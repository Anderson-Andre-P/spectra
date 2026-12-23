import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../application/permission_bloc.dart';
import '../../application/section_bloc.dart';
import '../../domain/entities/app_permission.dart';
import '../../domain/entities/network_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../system_format.dart';
import '../system_strings.dart';
import '../widgets/kv_card.dart';
import '../widgets/permission_notice_listener.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';
import '../widgets/wifi_card.dart';

import 'package:material_ui/material_ui.dart';

/// Wi-Fi and mobile network.
class NetworkTab extends StatelessWidget {
  const NetworkTab({super.key});

  static String signalLabel(DeviceStrings s, int? level) => switch (level) {
    3 => s.signalExcellent,
    2 => s.signalGood,
    1 => s.signalFair,
    0 => s.signalPoor,
    _ => DeviceStrings.unavailable,
  };

  static String standardLabel(String? v) => switch (v) {
    'wifi4' => 'Wi-Fi 4 (802.11n)',
    'wifi5' => 'Wi-Fi 5 (802.11ac)',
    'wifi6' => 'Wi-Fi 6 (802.11ax)',
    'wifi6e' => 'Wi-Fi 6E (802.11ax)',
    'wifi7' => 'Wi-Fi 7 (802.11be)',
    'legacy' => '802.11a/b/g',
    _ => DeviceStrings.unavailable,
  };

  static String _dbm(int? v) =>
      v == null ? DeviceStrings.unavailable : '$v dBm';

  /// The row action that fixes a missing permission, or `null`.
  static _RowAction? _actionFor(
    BuildContext context,
    PermissionsState state,
    AppPermission permission,
  ) {
    final status = state.statuses[permission];
    if (status == null) return null;
    final s = DeviceStrings.of(context);
    final bloc = context.read<PermissionBloc>();
    final location = permission == AppPermission.location;
    switch (status.state) {
      case PermissionState.granted:
        if (status.serviceOn) return null;
        return _RowAction(
          s.enableLocation,
          s.enableLocationForName,
          () => bloc.add(PermissionSettingsOpened(permission)),
        );
      case PermissionState.permanentlyDenied:
        return _RowAction(
          s.permissionOpenSettings,
          location ? s.openSettingsForLocation : s.openSettingsForPhone,
          () => bloc.add(PermissionSettingsOpened(permission)),
        );
      case PermissionState.denied:
        return _RowAction(
          s.permissionAllow,
          location ? s.allowLocationForName : s.allowPhoneForType,
          () => bloc.add(PermissionAllowed(permission)),
        );
    }
  }

  @override
  Widget build(BuildContext context) => PermissionNoticeListener(
    child: _GrantedRefresh(
      child: BlocBuilder<PermissionBloc, PermissionsState>(
        builder: (context, permissions) => _list(context, permissions),
      ),
    ),
  );

  Widget _list(BuildContext context, PermissionsState permissions) {
    final s = DeviceStrings.of(context);
    final t = SystemStrings.of(context);
    final c = context.colors;
    return SectionView<NetworkInfo>(
      builder: (context, n, history) {
        final wifi = n.wifi;
        final cell = n.cellular;
        final wifiAction = wifi?.ssid == null
            ? _actionFor(context, permissions, AppPermission.location)
            : null;
        final techAction = cell?.technology == null
            ? _actionFor(context, permissions, AppPermission.phone)
            : null;
        final tech = cell?.technology?.toUpperCase();
        final dbm = cell?.signalDbm;
        return TabList([
          if (wifi == null)
            AppSectionCard(
              title: s.wifi,
              children: [
                Text(
                  s.notConnected,
                  style: AppTypography.rowTitle.copyWith(color: c.textPrimary),
                ),
              ],
            )
          else
            WifiCard(
              title: s.wifi,
              name: DeviceFormat.text(wifi.ssid),
              level: signalBars(wifi.signalLevel),
              levelLabel: wifi.rssiDbm == null
                  ? null
                  : '${s.signal} ${signalLabel(s, wifi.signalLevel)}',
              history: history,
              action: wifiAction == null ? null : _linkFor(wifiAction),
              quality: _detail(s, t, wifi),
              chips: [
                if (wifi.frequencyMhz case final f?)
                  AppChip(label: t.ghz(formatDecimal(f / 1000, digits: 0))),
                if (wifi.linkSpeedMbps != null)
                  AppChip(label: t.mbps(wifi.linkSpeedMbps!)),
                if (wifi.rssiDbm != null) AppChip(label: _dbm(wifi.rssiDbm)),
                if (wifi.standard != null)
                  AppChip(
                    label: _generation(wifi.standard),
                    accent: AppAccent.green,
                  ),
              ],
            ),
          AppSectionCard(
            title: s.cellular,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      [
                        ?cell?.carrier,
                        ?tech,
                      ].join(' · ').ifEmpty(DeviceStrings.unavailable),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title.copyWith(color: c.textPrimary),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  if (dbm != null)
                    AppStatusPill(label: t.connected, tone: AppTone.success),
                ],
              ),
              ?(techAction == null ? null : _linkFor(techAction)),
              if (dbm != null)
                AppProgressBar(
                  value: SystemFormat.signalShare(dbm),
                  color: c.accent(AppAccent.emerald),
                  track: c.track,
                ),
              Text(
                dbm == null
                    ? '${s.signal} ${s.notAvailable.toLowerCase()}'
                    : t.signalDbm(dbm),
                style: AppTypography.chartCaption.copyWith(color: c.textMuted),
              ),
            ],
          ),
          if (wifi != null)
            KvCard(
              title: t.addresses,
              rows: [
                AppInfoRow(t.ipv4, DeviceFormat.text(wifi.localIp)),
                AppInfoRow(t.ipv6, DeviceFormat.text(wifi.ipv6)),
                AppInfoRow(t.gateway, DeviceFormat.text(wifi.gateway)),
                AppInfoRow(s.dns, DeviceFormat.text(wifi.dns)),
              ],
            ),
        ]);
      },
    );
  }

  static Widget _linkFor(_RowAction a) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ActionLink(
      label: a.label,
      semanticLabel: a.semanticLabel,
      onTap: a.onTap,
    ),
  );

  /// The lit bars of a signal level: poor 1, fair 2, good 3, excellent 4.
  static int signalBars(int? level) => level == null ? 0 : level + 1;

  /// "Wi-Fi 6" for `wifi6` (the standard's name without its 802.11 letters).
  static String _generation(String? v) => standardLabel(v).split(' (').first;

  /// The channel and the signal quality under the network name.
  static String? _detail(DeviceStrings s, SystemStrings t, WifiLink wifi) {
    final parts = [
      if (wifi.channel case final ch?) t.channel(ch),
      if (wifi.rssiDbm != null) signalLabel(s, wifi.signalLevel),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

/// Refreshes the Wi-Fi reading when a permission is just granted.
class _GrantedRefresh extends StatelessWidget {
  const _GrantedRefresh({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<PermissionBloc, PermissionsState>(
        listenWhen: (_, b) => b.justGranted,
        listener: (context, _) => context.read<SectionBloc<NetworkInfo>>().add(
          const SectionResumed(),
        ),
        child: child,
      );
}

/// A row action with the words a screen reader says for it.
class _RowAction {
  const _RowAction(this.label, this.semanticLabel, this.onTap);

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  (String, VoidCallback) get record => (label, onTap);
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
