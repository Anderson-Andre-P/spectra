import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spectra/core/session/session_bloc.dart';
import 'package:spectra/core/theme/app_theme.dart';
import 'package:spectra/features/home/presentation/home_strings.dart';
import 'package:spectra/features/home/presentation/pages/home_page.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState>
    implements SessionBloc {}

void main() {
  late _MockSessionBloc session;

  setUp(() {
    session = _MockSessionBloc();
    when(() => session.state).thenReturn(
      const SessionState.authenticated(
        SessionUser(id: '1', name: 'Ana Souza', email: 'ana@ex.com'),
      ),
    );
  });

  for (final dark in [false, true]) {
    testWidgets('greets the user and shows the placeholder '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          home: BlocProvider<SessionBloc>.value(
            value: session,
            child: const HomePage(),
          ),
        ),
      );
      expect(find.text('Olá, Ana'), findsOneWidget);
      expect(find.text(HomeStrings.emptyTitle), findsOneWidget);
    });
  }
}
