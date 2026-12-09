import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/app_info.dart';
import '../domain/usecases/read_app_info.dart';

sealed class AboutEvent extends Equatable {
  const AboutEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: read the app's version.
final class AboutStarted extends AboutEvent {
  const AboutStarted();
}

final class AboutState extends Equatable {
  const AboutState({this.info, this.loading = true});

  /// `null` until the read finishes; an empty [AppInfo] when unavailable.
  final AppInfo? info;
  final bool loading;

  @override
  List<Object?> get props => [info, loading];
}

/// Reads the app's version once. When the platform cannot give it the state
/// holds an empty [AppInfo], so the rows show "—".
class AboutBloc extends Bloc<AboutEvent, AboutState> {
  AboutBloc(this._readAppInfo) : super(const AboutState()) {
    on<AboutStarted>((event, emit) async {
      final result = await _readAppInfo(const NoParams());
      emit(
        AboutState(
          info: switch (result) {
            Success(:final value) => value,
            ResultFailure() => const AppInfo(),
          },
          loading: false,
        ),
      );
    });
  }

  final ReadAppInfo _readAppInfo;
}
