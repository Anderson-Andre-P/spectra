import 'about_strings.dart';

/// [AboutStrings] in American English.
class AboutStringsEn extends AboutStrings {
  const AboutStringsEn();

  @override
  String get title => 'About';

  @override
  String get description =>
      'Spectra shows what is inside your phone: processor, memory, storage, '
      'battery, display, cameras, sensors, network and system, with real '
      'readings from the device.';

  @override
  String get privacyNote =>
      'All readings stay on your device. The app has no account, uses no '
      'server and sends no data off the phone.';

  @override
  String get versionLabel => 'Version';

  @override
  String get buildLabel => 'Build';

  @override
  String get dataLabel => 'Data';

  @override
  String get dataValue => 'Only on this device';

  @override
  String get serverLabel => 'Server';

  @override
  String get serverValue => 'None';

  @override
  String get developerLabel => 'Developer';

  @override
  String get licenses => 'Open source licenses';

  @override
  String get contactSection => 'Contact';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get cannotOpen => 'No app available to open this.';

  @override
  String versionLine(String version) => '${AboutStrings.appName} v$version';

  @override
  String buildLine(String build) => 'Build $build';
}
