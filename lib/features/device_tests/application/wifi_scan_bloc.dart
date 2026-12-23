import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/usecases/scan_wifi.dart';
import 'signal_access.dart';

sealed class WifiScanEvent extends Equatable {
  const WifiScanEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened (or came back to the front): read the permission and,
/// when granted, scan.
final class WifiScanStarted extends WifiScanEvent {
  const WifiScanStarted();
}

/// "Permitir" in the app's dialog: show the system prompt, then scan.
final class WifiScanPermissionAllowed extends WifiScanEvent {
  const WifiScanPermissionAllowed();
}

/// "Abrir configurações" after a permanent refusal.
final class WifiScanSettingsRequested extends WifiScanEvent {
  const WifiScanSettingsRequested();
}

/// "Repetir" / "Escanear de novo": another scan.
final class WifiScanRepeated extends WifiScanEvent {
  const WifiScanRepeated();
}

final class WifiScanState extends Equatable {
  const WifiScanState({
    this.access = SignalAccess.checking,
    this.scanning = false,
    this.networks,
    this.failed = false,
  });

  final SignalAccess access;
  final bool scanning;

  /// The networks of the last scan, strongest first; `null` before one.
  final List<WifiNetwork>? networks;

  /// The last scan could not run (Wi-Fi off, no scanner).
  final bool failed;

  /// The scan saw at least one network.
  bool get passed => networks?.isNotEmpty ?? false;

  @override
  List<Object?> get props => [access, scanning, networks, failed];
}

/// The Wi-Fi scan test: needs the location permission.
class WifiScanBloc extends Bloc<WifiScanEvent, WifiScanState> {
  WifiScanBloc(this._access, this._scan) : super(const WifiScanState()) {
    // A new request replaces a scan in flight.
    on<WifiScanEvent>(
      (event, emit) => switch (event) {
        WifiScanStarted() => _onStarted(emit),
        WifiScanPermissionAllowed() => _onAllowed(emit),
        WifiScanSettingsRequested() => _access.openSettings(),
        WifiScanRepeated() => _onRepeated(emit),
      },
      transformer: restartable(),
    );
  }

  final SignalAccessGate _access;
  final ScanWifi _scan;

  Future<void> _onStarted(Emitter<WifiScanState> emit) async {
    final access = await _access.check();
    if (access != SignalAccess.granted) {
      return emit(WifiScanState(access: access));
    }
    await _run(emit);
  }

  Future<void> _onAllowed(Emitter<WifiScanState> emit) async {
    final access = await _access.request();
    if (access != SignalAccess.granted) {
      return emit(WifiScanState(access: access));
    }
    await _run(emit);
  }

  Future<void> _onRepeated(Emitter<WifiScanState> emit) async {
    if (state.access != SignalAccess.granted) return;
    await _run(emit);
  }

  Future<void> _run(Emitter<WifiScanState> emit) async {
    emit(
      WifiScanState(
        access: SignalAccess.granted,
        scanning: true,
        networks: state.networks,
      ),
    );
    final result = await _scan(const NoParams());
    emit(switch (result) {
      Success(:final value) => WifiScanState(
        access: SignalAccess.granted,
        networks: value,
      ),
      ResultFailure() => WifiScanState(
        access: SignalAccess.granted,
        networks: state.networks,
        failed: true,
      ),
    });
  }
}
