import 'about_strings.dart';

/// [AboutStrings] in Spanish.
class AboutStringsEs extends AboutStrings {
  const AboutStringsEs();

  @override
  String get title => 'Acerca de';

  @override
  String get description =>
      'Spectra muestra lo que hay dentro de tu teléfono: procesador, '
      'memoria, almacenamiento, batería, pantalla, cámaras, sensores, red y '
      'sistema, con lecturas reales del dispositivo.';

  @override
  String get privacyNote =>
      'Todas las lecturas se quedan en tu dispositivo. La app no tiene '
      'cuenta, no usa servidor y no envía datos fuera del teléfono.';

  @override
  String get versionLabel => 'Versión';

  @override
  String get buildLabel => 'Build';

  @override
  String get dataLabel => 'Datos';

  @override
  String get dataValue => 'Solo en este dispositivo';

  @override
  String get serverLabel => 'Servidor';

  @override
  String get serverValue => 'Ninguno';

  @override
  String get developerLabel => 'Desarrollador';

  @override
  String get licenses => 'Licencias de código abierto';

  @override
  String get contactSection => 'Contacto';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get cannotOpen => 'No hay ninguna app disponible para abrir esto.';

  @override
  String versionLine(String version) => '${AboutStrings.appName} v$version';

  @override
  String buildLine(String build) => 'Build $build';
}
