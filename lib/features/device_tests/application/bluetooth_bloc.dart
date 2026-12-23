import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/hardware_readings.dart';
import '../domain/usecases/read_bluetooth.dart';
import '../domain/usecases/run_output.dart';

sealed class BluetoothEvent extends Equatable {
  const BluetoothEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: read the adapter now and again every
/// [BluetoothBloc.interval] until it is on.
final class BluetoothStarted extends BluetoothEvent {
  const BluetoothStarted();
}

/// "Ativar": open the system Bluetooth settings.
final class BluetoothSettingsRequested extends BluetoothEvent {
  const BluetoothSettingsRequested();
}

final class BluetoothState extends Equatable {
  const BluetoothState({this.on, this.unavailable = false});

  /// The adapter is on; `null` before it was read.
  final bool? on;

  /// The phone cannot tell (no Bluetooth, or no native side).
  final bool unavailable;

  @override
  List<Object?> get props => [on, unavailable];
}

/// The Bluetooth test: it passes when the adapter is on. While it is off the
/// bloc keeps reading it, so turning it on in the settings is noticed.
class BluetoothBloc extends Bloc<BluetoothEvent, BluetoothState> {
  BluetoothBloc(
    this._read,
    this._run, {
    this.interval = const Duration(seconds: 2),
  }) : super(const BluetoothState()) {
    on<BluetoothStarted>(_onStarted, transformer: restartable());
    on<BluetoothSettingsRequested>(
      (event, emit) => _run(const BluetoothSettingsOpened()),
      transformer: droppable(),
    );
  }

  final ReadBluetooth _read;
  final RunOutput _run;
  final Duration interval;

  Future<void> _onStarted(
    BluetoothStarted event,
    Emitter<BluetoothState> emit,
  ) async {
    // Forget an earlier "on": "Repetir" must notice it turning on again.
    if (state.on != null || state.unavailable) emit(const BluetoothState());
    while (!emit.isDone) {
      final result = await _read(const NoParams());
      if (emit.isDone) return;
      switch (result) {
        case Success(:final value) when value == null:
        case ResultFailure():
          emit(const BluetoothState(unavailable: true));
          return;
        case Success(:final value):
          emit(BluetoothState(on: value));
          if (value == true) return;
      }
      await Future<void>.delayed(interval);
    }
  }
}
