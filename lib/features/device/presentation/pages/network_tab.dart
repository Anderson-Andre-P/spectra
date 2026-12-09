import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/permission_bloc.dart';
import '../../application/section_bloc.dart';
import '../../domain/entities/app_permission.dart';
import '../../domain/entities/network_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/permission_notice_listener.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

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
    return SectionView<NetworkInfo>(
      builder: (context, n, _) {
        final wifi = n.wifi;
        final cell = n.cellular;
        final wifiAction = wifi?.ssid == null
            ? _actionFor(context, permissions, AppPermission.location)
            : null;
        final techAction = cell?.technology == null
            ? _actionFor(context, permissions, AppPermission.phone)
            : null;
        final freq = wifi?.frequencyMhz;
        final channel = wifi?.channel;
        return TabList([
          SectionOverline(s.wifi),
          if (wifi == null)
            AppInfoRows(rows: [AppInfoRow(s.wifi, s.notConnected)])
          else
            AppInfoRows(
              rows: [
                AppInfoRow(
                  s.network,
                  DeviceFormat.text(wifi.ssid),
                  action: wifiAction?.record,
                  actionSemanticLabel: wifiAction?.semanticLabel,
                ),
                AppInfoRow(
                  s.signal,
                  wifi.rssiDbm == null
                      ? DeviceStrings.unavailable
                      : '${_dbm(wifi.rssiDbm)} · ${signalLabel(s, wifi.signalLevel)}',
                ),
                AppInfoRow(
                  s.linkSpeed,
                  wifi.linkSpeedMbps == null
                      ? DeviceStrings.unavailable
                      : '${wifi.linkSpeedMbps} Mbps',
                ),
                AppInfoRow(
                  s.frequency,
                  freq == null
                      ? DeviceStrings.unavailable
                      : channel == null
                      ? '${formatDecimal(freq / 1000, digits: 0)} GHz'
                      : s.channelOf(
                          '${formatDecimal(freq / 1000, digits: 0)} GHz',
                          channel,
                        ),
                ),
                AppInfoRow(s.standard, standardLabel(wifi.standard)),
                AppInfoRow(s.localIp, DeviceFormat.text(wifi.localIp)),
                AppInfoRow(s.dns, DeviceFormat.text(wifi.dns)),
              ],
            ),
          SectionOverline(s.cellular),
          AppInfoRows(
            rows: [
              AppInfoRow(s.carrier, DeviceFormat.text(cell?.carrier)),
              AppInfoRow(
                s.technology,
                DeviceFormat.text(cell?.technology?.toUpperCase()),
                action: techAction?.record,
                actionSemanticLabel: techAction?.semanticLabel,
              ),
              AppInfoRow(s.signal, _dbm(cell?.signalDbm)),
            ],
          ),
        ]);
      },
    );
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
        listener: (context, _) => context
            .read<SectionBloc<NetworkInfo>>()
            .add(const SectionResumed()),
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
