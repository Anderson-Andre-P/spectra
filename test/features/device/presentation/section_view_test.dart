import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spectra/core/error/failure.dart';
import 'package:spectra/core/error/result.dart';
import 'package:spectra/core/usecase/usecase.dart';
import 'package:spectra/core/widgets/app_state_views.dart';
import 'package:spectra/core/widgets/app_visibility_listener.dart';
import 'package:spectra/features/device/application/section_bloc.dart';
import 'package:spectra/features/device/presentation/device_strings_pt.dart';
import 'package:spectra/features/device/presentation/widgets/section_view.dart';

import '../../../helpers/pump_app.dart';

class _Read implements UseCase<int, NoParams> {
  _Read(this.result);

  final Result<int> result;

  @override
  Future<Result<int>> call(NoParams params) async => result;
}

Widget _view(Result<int> result) => BlocProvider(
  create: (_) => SectionBloc<int>(_Read(result))..add(const SectionStarted()),
  child: SectionView<int>(builder: (_, data, _) => Text('value $data')),
);

void main() {
  testBothThemes('shows the loading state, then the reading', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _view(const Success(7)), dark: dark);
    expect(find.byType(AppLoadingView), findsOneWidget);
    await tester.pump();
    expect(find.text('value 7'), findsOneWidget);
  });

  testBothThemes('shows the retry state when the first read fails', (
    tester,
    dark,
  ) async {
    await pumpApp(
      tester,
      _view(const ResultFailure(UnavailableFailure())),
      dark: dark,
    );
    await tester.pump();
    expect(find.text(const DeviceStringsPt().errorTitle), findsOneWidget);
    expect(find.text(const DeviceStringsPt().retry), findsOneWidget);
  });

  testBothThemes('watches visibility only when it may pause the bloc', (
    tester,
    dark,
  ) async {
    await pumpApp(tester, _view(const Success(1)), dark: dark);
    expect(find.byType(AppVisibilityListener), findsOneWidget);

    await pumpApp(
      tester,
      BlocProvider(
        create: (_) =>
            SectionBloc<int>(_Read(const Success(1)))
              ..add(const SectionStarted()),
        child: SectionView<int>(
          pausable: false,
          builder: (_, data, _) => Text('value $data'),
        ),
      ),
      dark: dark,
    );
    expect(find.byType(AppVisibilityListener), findsNothing);
  });
}
