import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/signal_readings.dart';
import '../domain/usecases/watch_signals.dart';
import 'signal_access.dart';

sealed class BluetoothScanEvent extends Equatable {
  const BluetoothScanEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened (or came back to the front, or the adapter turned on):
/// read the permission and, when granted, scan.
final class BluetoothScanStarted extends BluetoothScanEvent {
  const BluetoothScanStarted();
}

/// The screen is covered or the app went to the background: stop scanning.
final class BluetoothScanPaused extends BluetoothScanEvent {
  const BluetoothScanPaused();
}

/// "Permitir" in the app's dialog: show the system prompt, then scan.
final class BluetoothScanPermissionAllowed extends BluetoothScanEvent {
  const BluetoothScanPermissionAllowed();
}

/// "Abrir configurações" after a permanent refusal.
final class BluetoothScanSettingsRequested extends BluetoothScanEvent {
  const BluetoothScanSettingsRequested();
}

/// "Escanear de novo": forget the list and scan again.
final class BluetoothScanRepeated extends BluetoothScanEvent {
  const BluetoothScanRepeated();
}

final class BluetoothScanState extends Equatable {
  const BluetoothScanState({
    this.access = SignalAccess.checking,
    this.scanning = false,
    this.devices = const [],
    this.failed = false,
  });

  final SignalAccess access;

  /// A scan is running.
  final bool scanning;

  /// The devices seen by the scan, strongest first.
  final List<NearbyBluetoothDevice> devices;

  /// The last scan could not run (adapter off, no scanner).
  final bool failed;

  @override
  List<Object?> get props => [access, scanning, devices, failed];
}

/// The Bluetooth scan: needs `BLUETOOTH_SCAN` (the location permission before
/// Android 12). The native scan lasts a few seconds and then closes the
/// stream; "Escanear de novo" starts another.
class BluetoothScanBloc extends Bloc<BluetoothScanEvent, BluetoothScanState> {
  BluetoothScanBloc(this._access, this._watch)
    : super(const BluetoothScanState()) {
    // A new event ends the stream of the one before (pause, restart).
    on<BluetoothScanEvent>(
      (event, emit) => switch (event) {
        BluetoothScanStarted() => _onStarted(emit),
        BluetoothScanPaused() => Future<void>.value(),
        BluetoothScanPermissionAllowed() => _onAllowed(emit),
        BluetoothScanSettingsRequested() => _access.openSettings(),
        BluetoothScanRepeated() => _onRepeated(emit),
      },
      transformer: restartable(),
    );
  }

  final SignalAccessGate _access;
  final WatchBluetoothScan _watch;

  Future<void> _onStarted(Emitter<BluetoothScanState> emit) async {
    final access = await _access.check();
    if (access != SignalAccess.granted) {
      return emit(BluetoothScanState(access: access));
    }
    await _scan(emit, keep: state.devices);
  }

  Future<void> _onAllowed(Emitter<BluetoothScanState> emit) async {
    final access = await _access.request();
    if (access != SignalAccess.granted) {
      return emit(BluetoothScanState(access: access));
    }
    await _scan(emit);
  }

  Future<void> _onRepeated(Emitter<BluetoothScanState> emit) async {
    if (state.access != SignalAccess.granted) return;
    await _scan(emit);
  }

  Future<void> _scan(
    Emitter<BluetoothScanState> emit, {
    List<NearbyBluetoothDevice> keep = const [],
  }) async {
    emit(
      BluetoothScanState(
        access: SignalAccess.granted,
        scanning: true,
        devices: keep,
      ),
    );
    var seen = keep;
    await emit.forEach<List<NearbyBluetoothDevice>>(
      _watch(),
      onData: (devices) {
        seen = devices;
        return BluetoothScanState(
          access: SignalAccess.granted,
          scanning: true,
          devices: devices,
        );
      },
      onError: (_, _) => BluetoothScanState(
        access: SignalAccess.granted,
        devices: seen,
        failed: true,
      ),
    );
    // The stream closed: the scan is over (an error already ended it).
    if (!emit.isDone && state.scanning) {
      emit(BluetoothScanState(access: SignalAccess.granted, devices: seen));
    }
  }
}
