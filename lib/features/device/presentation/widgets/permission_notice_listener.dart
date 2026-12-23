import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_permission_dialog.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../application/permission_bloc.dart';
import '../../domain/entities/app_permission.dart';
import '../device_strings.dart';

/// Reacts to the [PermissionBloc] above it: shows the app's own notice before
/// the system prompt, only while [child] is seen (a branch can stay alive
/// under other tabs), holding a notice issued meanwhile until it is seen
/// again, and rechecks the permissions on return.
class PermissionNoticeListener extends StatefulWidget {
  const PermissionNoticeListener({super.key, required this.child});

  final Widget child;

  @override
  State<PermissionNoticeListener> createState() =>
      _PermissionNoticeListenerState();
}

class _PermissionNoticeListenerState extends State<PermissionNoticeListener> {
  bool _visible = true;
  PermissionsState? _held;

  void _onVisibility(bool visible) {
    _visible = visible;
    if (!visible) return;
    context.read<PermissionBloc>().add(const PermissionsRechecked());
    // Visibility changes arrive while the tree builds: open the dialog after.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final held = _held;
      if (!mounted || !_visible || held == null) return;
      _held = null;
      _showNotice(context, held);
    });
  }

  void _onNotice(BuildContext context, PermissionsState state) {
    if (_visible) {
      _showNotice(context, state);
    } else {
      _held = state;
    }
  }

  /// The notice for the permission, in the app's own words, before the system
  /// prompt. Dismissing it counts as "not now".
  static Future<void> _showNotice(
    BuildContext context,
    PermissionsState state,
  ) async {
    final permission = state.notice;
    if (permission == null) return;
    final bloc = context.read<PermissionBloc>();
    final s = DeviceStrings.of(context);
    final forever =
        state.statuses[permission]?.state == PermissionState.permanentlyDenied;
    final (icon, title, body) = switch (permission) {
      AppPermission.location => (
        Icons.location_on_outlined,
        s.locationNoticeTitle,
        s.locationNoticeBody,
      ),
      AppPermission.phone => (
        Icons.phone_outlined,
        s.phoneNoticeTitle,
        s.phoneNoticeBody,
      ),
      AppPermission.notification => (
        Icons.notifications_outlined,
        s.notificationNoticeTitle,
        s.notificationNoticeBody,
      ),
      AppPermission.microphone => (
        Icons.mic,
        s.microphoneNoticeTitle,
        s.microphoneNoticeBody,
      ),
      AppPermission.activity => (
        Icons.directions_walk_outlined,
        s.activityNoticeTitle,
        s.activityNoticeBody,
      ),
    };
    final allowed = await showAppPermissionDialog(
      context,
      icon: icon,
      title: title,
      body: body,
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
