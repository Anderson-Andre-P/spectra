import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/navigation/app_router.dart';
import 'core/di/injection_container.dart';
import 'core/theme/mode/theme_mode_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();

  sl<ThemeModeBloc>().add(const ThemeModeStarted());
  runApp(App(router: AppRouter.create()));
}
