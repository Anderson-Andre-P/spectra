import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_permission_dialog.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/permission_bloc.dart';
import '../../domain/entities/app_permission.dart';
import '../device_strings.dart';

/// Offers the notification notice (frame 35) over [child] when the
/// notification [PermissionBloc] issues it: once per visit, never after
/// "not now". A notice issued while [child] is not seen (another tab, the
/// app in the background) waits until it is seen again.
class NotificationNotice extends StatefulWidget {
  const NotificationNotice({super.key, required this.child});

  final Widget child;

  @override
  State<NotificationNotice> createState() => _NotificationNoticeState();
}

class _NotificationNoticeState extends State<NotificationNotice> {
  bool _visible = true;
  PermissionsState? _held;

  void _onVisibility(bool visible) {
    _visible = visible;
    if (!visible) return;
    // Visibility changes arrive while the tree builds: open the dialog after.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final held = _held;
      if (!mounted || !_visible || held == null) return;
      _held = null;
      _show(held);
    });
  }

  void _onNotice(BuildContext context, PermissionsState state) {
    if (_visible) {
      _show(state);
    } else {
      _held = state;
    }
  }

  /// The notice in the app's own words, before the system prompt.
  /// Dismissing it counts as "not now".
  Future<void> _show(PermissionsState state) async {
    final permission = state.notice;
    if (permission == null) return;
    final bloc = context.read<PermissionBloc>();
    final s = DeviceStrings.of(context);
    final forever =
        state.statuses[permission]?.state == PermissionState.permanentlyDenied;
    final allowed = await showAppPermissionDialog(
      context,
      icon: Icons.notifications_outlined,
      title: s.notificationNoticeTitle,
      body: s.notificationNoticeBody,
      allowLabel: forever ? s.permissionOpenSettings : s.permissionAllow,
      notNowLabel: s.permissionNotNow,
    );
    if (allowed ?? false) {
      bloc.add(
        forever
            ? PermissionSettingsOpened(permission)
            : PermissionAllowed(permission),
      );
    } else {
      bloc.add(PermissionNotNow(permission));
    }
  }

  @override
  Widget build(BuildContext context) => AppVisibilityListener(
    onVisibilityChanged: _onVisibility,
    child: BlocListener<PermissionBloc, PermissionsState>(
      listenWhen: (a, b) => a.noticeId != b.noticeId && b.notice != null,
      listener: _onNotice,
      child: widget.child,
    ),
  );
}
