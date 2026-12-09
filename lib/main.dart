import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/navigation/app_router.dart';
import 'core/di/injection_container.dart';
import 'core/usecase/usecase.dart';
import 'features/settings/application/preferences_bloc.dart';
import 'features/settings/domain/entities/app_preferences.dart';
import 'features/settings/domain/usecases/read_preferences.dart';
import 'features/settings/domain/usecases/save_language.dart';
import 'features/settings/domain/usecases/save_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies(await SharedPreferences.getInstance());

  // A failed read starts from the defaults (follow the phone).
  final initial = (await sl<ReadPreferences>()(const NoParams()))
      .fold((prefs) => prefs, (_) => const AppPreferences());

  runApp(
    BlocProvider(
      create: (_) => PreferencesBloc(
        initial: initial,
        saveTheme: sl<SaveTheme>(),
        saveLanguage: sl<SaveLanguage>(),
      ),
      child: App(router: AppRouter.create()),
    ),
  );
}
