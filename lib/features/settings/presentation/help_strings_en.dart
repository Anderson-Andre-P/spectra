import 'package:material_ui/material_ui.dart';

import '../application/faq_item.dart';
import 'help_strings.dart';

/// [HelpStrings] in American English.
class HelpStringsEn extends HelpStrings {
  const HelpStringsEn();

  @override
  String get title => 'Help center';

  @override
  String get heading => 'How can we help?';

  @override
  String get subtitle =>
      'Answers to the most common questions. Tap a question to read it.';

  @override
  String get searchHint => 'Search help';

  @override
  String get sectionTitle => 'Frequently asked questions';

  @override
  String get expandAll => 'Expand all';

  @override
  String get collapseAll => 'Collapse all';

  @override
  String get emptyTitle => 'Nothing found';

  @override
  String get emptyMessage => 'Try other words or contact the developer.';

  @override
  String get contactTitle => 'Still have a question?';

  @override
  String get contactBody => 'Reach the developer by e-mail.';

  @override
  String get contactButton => 'Contact';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get cannotOpen => 'No app available to open this.';

  @override
  List<FaqItem> get faq => const [
    FaqItem(
      id: 'dash',
      icon: Icons.help_outline,
      keywords: ['dash', 'unavailable', 'missing'],
      question: 'Why do some values show as “—”?',
      answer:
          'Not every device reports every reading. When Android or the '
          'manufacturer does not provide a value, Spectra shows “—” instead '
          'of making up a number.',
    ),
    FaqItem(
      id: 'location',
      icon: Icons.location_on,
      keywords: ['permission', 'location', 'wi-fi', 'gps'],
      question: 'Why does the app ask for location access?',
      answer:
          'Android only shows the Wi-Fi network name to apps with location '
          'access. Spectra uses that access only to read the network name, '
          'on your device. Nothing is sent outside the phone.',
    ),
    FaqItem(
      id: 'phone',
      icon: Icons.smartphone,
      keywords: ['permission', 'phone', 'carrier', 'mobile network'],
      question: 'Why does the app ask for phone access?',
      answer:
          'To show the mobile network type (2G, 3G, 4G or 5G), Android '
          'requires the phone permission. Spectra does not read calls, '
          'contacts or your number.',
    ),
    FaqItem(
      id: 'data',
      icon: Icons.cloud_off,
      keywords: ['privacy', 'server', 'account'],
      question: 'Is my data sent anywhere?',
      answer:
          'No. Spectra has no account and no server; every reading stays on '
          'your device.',
    ),
    FaqItem(
      id: 'accuracy',
      icon: Icons.trending_up,
      keywords: ['precision', 'estimate'],
      question: 'Are the readings accurate?',
      answer:
          'They come straight from Android and the manufacturer. Some values '
          'are estimates or change every second, like temperature and CPU '
          'frequency.',
    ),
    FaqItem(
      id: 'appearance',
      icon: Icons.settings,
      keywords: ['theme', 'language', 'dark', 'light'],
      question: 'How do I change the theme or language?',
      answer:
          'In Settings, choose the theme (Light, Dark or System) and tap '
          'Language to change the app language.',
    ),
    FaqItem(
      id: 'history',
      icon: Icons.history,
      keywords: ['histórico', 'background', 'notification'],
      question: 'What is the background history?',
      answer:
          'On Android, Spectra records CPU, GPU, memory, battery and '
          'temperatures every 10 seconds and keeps the last 70 minutes, '
          'only on your device, for the charts on the home screen. A '
          'notification says the recording is on and has a Stop button. '
          'You turn it on or off in Settings, under Data.',
    ),
    FaqItem(
      id: 'ios',
      icon: Icons.info,
      keywords: ['iphone', 'apple'],
      question: 'Why does the iPhone show less information?',
      answer:
          'iOS gives apps less hardware data. That is why, on the iPhone, '
          'many readings show as “—”.',
    ),
  ];
}
