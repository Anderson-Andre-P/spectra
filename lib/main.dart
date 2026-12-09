import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/navigation/app_router.dart';
import 'core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();

  runApp(App(router: AppRouter.create()));
}
