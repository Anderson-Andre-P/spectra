import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spectra/core/platform/device_channel.dart';
import 'package:spectra/core/widgets/app_switch.dart';
import 'package:spectra/features/settings/application/background_history_bloc.dart';
import 'package:spectra/features/settings/application/preferences_bloc.dart';
import 'package:spectra/features/settings/data/background_history_repository_impl.dart';
import 'package:spectra/features/settings/domain/entities/app_preferences.dart';
import 'package:spectra/features/settings/domain/usecases/read_background_history.dart';
import 'package:spectra/features/settings/domain/usecases/set_background_history.dart';
import 'package:spectra/features/settings/presentation/pages/settings_page.dart';
import 'package:spectra/features/settings/presentation/settings_strings_pt.dart';

import '../../../helpers/pump_app.dart';

class _PrefsBloc extends MockBloc<PreferencesEvent, PreferencesState>
    implements PreferencesBloc {}

class _Channel implements DeviceChannel {
  bool enabled = false;
  final calls = <String>[];

  @override
  Future<bool> historyEnabled() async {
    calls.add('historyEnabled');
    return enabled;
  }

  @override
  Future<void> setHistoryEnabled(bool on) async {
    calls.add('set($on)');
    enabled = on;
  }

  @override
  Future<void> startHistory() async => calls.add('start');

  @override
  Future<void> stopHistory() async => calls.add('stop');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _s = SettingsStringsPt();

/// Lets the bloc's reads and writes (a few microtask hops) and the switch's
/// animation finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _Channel channel;
  late _PrefsBloc prefs;

  setUp(() {
    channel = _Channel();
    prefs = _PrefsBloc();
    when(() => prefs.state)
        .thenReturn(const PreferencesState(AppPreferences()));
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    bool show = true,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<PreferencesBloc>.value(value: prefs),
            // Built here, inside the test's fake-async zone, so its events
            // run when the test pumps.
            BlocProvider<BackgroundHistoryBloc>(
              create: (_) {
                final repo = BackgroundHistoryRepositoryImpl(channel);
                return BackgroundHistoryBloc(
                  read: ReadBackgroundHistory(repo),
                  set: SetBackgroundHistory(repo),
                )..add(const BackgroundHistoryRefreshed());
              },
            ),
          ],
          child: SettingsPage(
            onBack: () {},
            onOpenHelp: () {},
            onOpenTerms: () {},
            onOpenPrivacy: () {},
            onOpenAbout: () {},
            showBackgroundHistory: show,
          ),
        ),
      ),
      dark: dark,
    );
    await settle(tester);
  }

  bool switchOn(WidgetTester tester) {
    final box = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(AppSwitch),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return (box.alignment as Alignment) == Alignment.centerRight;
  }

  testBothThemes('shows the DADOS group with the history row', (
    tester,
    dark,
  ) async {
    await pump(tester, dark: dark);
    expect(find.text(_s.data.toUpperCase()), findsOneWidget);
    expect(find.text(_s.backgroundHistory), findsOneWidget);
    expect(find.text(_s.backgroundHistoryHint), findsOneWidget);
  });

  testWidgets('the group is hidden where there is no history service', (
    tester,
  ) async {
    await pump(tester, show: false);
    expect(find.text(_s.data.toUpperCase()), findsNothing);
    expect(find.byType(AppSwitch), findsNothing);
  });

  testWidgets('the switch reflects what the platform says on open', (
    tester,
  ) async {
    channel.enabled = true;
    await pump(tester);
    expect(switchOn(tester), isTrue);
  });

  testWidgets('"Parar" turned it off natively: opening shows off', (
    tester,
  ) async {
    channel.enabled = false;
    await pump(tester);
    expect(switchOn(tester), isFalse);
  });

  testWidgets('turning on sets the flag and starts the service', (
    tester,
  ) async {
    await pump(tester);
    channel.calls.clear();
    await tester.tap(find.text(_s.backgroundHistory));
    await settle(tester);
    expect(channel.calls, ['set(true)', 'start']);
    expect(switchOn(tester), isTrue);
  });

  testWidgets('turning off sets the flag and stops the service', (
    tester,
  ) async {
    channel.enabled = true;
    await pump(tester);
    channel.calls.clear();
    await tester.tap(find.text(_s.backgroundHistory));
    await settle(tester);
    expect(channel.calls, ['set(false)', 'stop']);
    expect(switchOn(tester), isFalse);
  });

  testWidgets('coming back to the app re-reads the switch', (tester) async {
    channel.enabled = true;
    await pump(tester);
    expect(switchOn(tester), isTrue);

    channel.enabled = false; // "Parar" in the notification
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(switchOn(tester), isFalse);
  });

  testWidgets('does not overflow at text scale 2', (tester) async {
    await pump(tester, textScale: 2);
    await tester.scrollUntilVisible(
      find.text(_s.backgroundHistory),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
