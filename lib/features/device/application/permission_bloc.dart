import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/app_permission.dart';
import '../domain/usecases/open_permission_settings.dart';

sealed class PermissionEvent {
  const PermissionEvent();
}

/// The tab that needs the permissions was shown; the first one starts the flow.
final class PermissionsTabShown extends PermissionEvent {
  const PermissionsTabShown();
}

/// The user accepted the app's own notice: ask the system.
final class PermissionAllowed extends PermissionEvent {
  const PermissionAllowed(this.permission);
  final AppPermission permission;
}

/// The user chose "not now" in the app's own notice.
final class PermissionNotNow extends PermissionEvent {
  const PermissionNotNow(this.permission);
  final AppPermission permission;
}

/// The user chose the settings action (permanently denied, or location off).
final class PermissionSettingsOpened extends PermissionEvent {
  const PermissionSettingsOpened(this.permission);
  final AppPermission permission;
}

/// The app resumed or the tab is visible again: read both permissions anew.
final class PermissionsRechecked extends PermissionEvent {
  const PermissionsRechecked();
}

final class PermissionsState extends Equatable {
  const PermissionsState({
    this.statuses = const {},
    this.notice,
    this.noticeId = 0,
    this.justGranted = false,
  });

  /// What is known so far; a permission that could not be read is absent.
  final Map<AppPermission, PermissionStatus> statuses;

  /// The permission whose notice the page should show. One-shot effect:
  /// the page reacts when [noticeId] changes, not when [notice] does.
  final AppPermission? notice;

  /// Incremented each time a notice is issued, so an equal-looking state
  /// still reaches a listener.
  final int noticeId;

  /// A permission was just granted: the page should refresh its reading.
  final bool justGranted;

  @override
  List<Object?> get props => [statuses, notice, noticeId, justGranted];
}

/// Drives the in-context permission flow: the app's own notice comes before
/// the system prompt, location first, then phone. A failed read keeps the
/// previous status (and no status means no notice); it never crashes.
class PermissionBloc extends Bloc<PermissionEvent, PermissionsState> {
  PermissionBloc(
    this._check,
    this._request,
    this._decline,
    this._openSettings, {
    this.permissions = const [AppPermission.location, AppPermission.phone],
  }) : super(const PermissionsState()) {
    // Sequential: a recheck arriving while a request is pending waits for it.
    on<PermissionEvent>(_handle, transformer: _sequential);
  }

  final UseCase<PermissionStatus, AppPermission> _check;
  final UseCase<PermissionStatus, AppPermission> _request;
  final UseCase<void, AppPermission> _decline;
  final UseCase<void, PermissionSettings> _openSettings;

  /// The permissions this bloc drives, in the order their notices appear.
  final List<AppPermission> permissions;
  bool _started = false;

  /// Permissions already offered a notice in this bloc's life.
  final _offered = <AppPermission>{};

  static EventTransformer<PermissionEvent> get _sequential =>
      (events, mapper) => events.asyncExpand(mapper);

  Future<void> _handle(
    PermissionEvent event,
    Emitter<PermissionsState> emit,
  ) async {
    switch (event) {
      case PermissionsTabShown():
        if (_started) return;
        final statuses = await _readAll();
        _started = _isComplete(statuses);
        _emit(emit, statuses, notice: _pending(statuses));
      case PermissionAllowed(:final permission):
        // The system no longer prompts a permanently denied permission: an
        // explicit Allow goes to the settings instead of doing nothing.
        if (state.statuses[permission]?.state ==
            PermissionState.permanentlyDenied) {
          await _openSettings(PermissionSettings.app);
          return;
        }
        final result = await _request(permission);
        final statuses = {...state.statuses};
        if (result case Success<PermissionStatus>(:final value)) {
          statuses[permission] = value;
          // A system refusal is remembered like "not now", so a later visit
          // does not show the same notice again.
          if (value.state != PermissionState.granted) {
            await _decline(permission);
            statuses[permission] = PermissionStatus(
              state: value.state,
              serviceOn: value.serviceOn,
              declined: true,
            );
          }
        }
        _emit(
          emit,
          statuses,
          notice: _pending(statuses),
          justGranted: _newlyGranted(statuses),
        );
      case PermissionNotNow(:final permission):
        await _decline(permission);
        final statuses = {...state.statuses};
        final current = statuses[permission];
        if (current != null) {
          statuses[permission] = PermissionStatus(
            state: current.state,
            serviceOn: current.serviceOn,
            declined: true,
          );
        }
        _emit(emit, statuses, notice: _pending(statuses));
      case PermissionSettingsOpened(:final permission):
        final status = state.statuses[permission];
        final location =
            permission == AppPermission.location &&
            status != null &&
            status.state == PermissionState.granted &&
            !status.serviceOn;
        await _openSettings(
          location ? PermissionSettings.location : PermissionSettings.app,
        );
      case PermissionsRechecked():
        final statuses = await _readAll();
        // A start where reads failed has not offered anything yet.
        final first = !_started && _isComplete(statuses);
        _started = _started || first;
        _emit(
          emit,
          statuses,
          notice: first ? _pending(statuses) : null,
          justGranted: _newlyGranted(statuses),
        );
    }
  }

  Future<Map<AppPermission, PermissionStatus>> _readAll() async {
    final statuses = {...state.statuses};
    for (final permission in permissions) {
      final result = await _check(permission);
      if (result case Success<PermissionStatus>(:final value)) {
        statuses[permission] = value;
      }
    }
    return statuses;
  }

  bool _isComplete(Map<AppPermission, PermissionStatus> statuses) =>
      permissions.every(statuses.containsKey);

  /// The first of [permissions] that is denied, not
  /// declined and not yet offered; marks it offered.
  AppPermission? _pending(Map<AppPermission, PermissionStatus> statuses) {
    for (final permission in permissions) {
      final status = statuses[permission];
      if (!_offered.contains(permission) &&
          status != null &&
          status.state != PermissionState.granted &&
          !status.declined) {
        _offered.add(permission);
        return permission;
      }
    }
    return null;
  }

  bool _newlyGranted(Map<AppPermission, PermissionStatus> next) =>
      next.entries.any(
        (e) =>
            e.value.state == PermissionState.granted &&
            state.statuses[e.key]?.state != PermissionState.granted &&
            state.statuses[e.key] != null,
      );

  void _emit(
    Emitter<PermissionsState> emit,
    Map<AppPermission, PermissionStatus> statuses, {
    AppPermission? notice,
    bool justGranted = false,
  }) => emit(
    PermissionsState(
      statuses: statuses,
      notice: notice,
      noticeId: notice == null ? state.noticeId : state.noticeId + 1,
      justGranted: justGranted,
    ),
  );
}
