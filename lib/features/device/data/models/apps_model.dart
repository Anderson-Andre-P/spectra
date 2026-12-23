import '../../domain/entities/installed_app.dart';
import 'map_reader.dart';

/// Builds the apps of the native `apps` section, dropping any entry without
/// a name or package.
List<InstalledApp> appsFromMap(Map<String, Object?> raw) => [
  for (final a in MapReader(raw).maps('apps'))
    if (a.str('name') case final name?)
      if (a.str('packageName') case final pkg?)
        InstalledApp(
          name: name,
          packageName: pkg,
          versionName: a.str('versionName'),
          targetSdk: a.integer('targetSdk'),
          sizeBytes: a.integer('sizeBytes'),
          isSystem: a.boolean('isSystem'),
          isFlutter: a.boolean('isFlutter'),
          iconPng: a.bytes('iconPng'),
        ),
];
