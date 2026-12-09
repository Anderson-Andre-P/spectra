import 'package:material_ui/material_ui.dart';

import '../../../core/constants/contact.dart';
import 'legal_document.dart';
import 'legal_strings.dart';

/// [LegalStrings] in American English.
class LegalStringsEn extends LegalStrings {
  const LegalStringsEn();

  static const _meta = 'Version 1.0 · Effective December 9, 2026';
  static const _footer = '© 2026 ${Contact.owner}';

  @override
  LegalDocument get terms => const LegalDocument(
    title: 'Terms of use',
    meta: _meta,
    intro:
        'These terms govern the use of Spectra. By installing and using the '
        'app, you agree to them.',
    summaryTitle: 'In short',
    summary: [
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Everything stays on the device',
        body: 'Spectra reads hardware and system data only on your phone.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'No account, no server',
        body: 'There is no sign-up, no ads and no usage analytics.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Informative readings',
        body: 'Some values may vary or not exist on certain devices.',
      ),
    ],
    sections: [
      LegalSection(
        title: 'Acceptance of these terms',
        body:
            'By installing or using Spectra, you agree to these terms. If you '
            'do not agree, uninstall the app.',
      ),
      LegalSection(
        title: 'What Spectra does',
        body:
            'Spectra shows information about your device: hardware, sensors '
            'and system. It only reads data; it does not change any phone '
            'setting.',
      ),
      LegalSection(
        title: 'Permitted use',
        body:
            'Use the app for personal and informative purposes. Do not copy, '
            'modify or redistribute the app without permission.',
      ),
      LegalSection(
        title: 'Accuracy of readings',
        body:
            'Readings come from Android and the manufacturer. They may vary or '
            'not exist on some devices; when a value does not exist, the app '
            'shows “—”.',
      ),
      LegalSection(
        title: 'Permissions',
        body:
            'Some readings need access to location or to the phone. The app '
            'explains the reason before asking, and you can deny or revoke '
            'access in the system settings.',
      ),
      LegalSection(
        title: 'No account, no server',
        body:
            'Spectra has no sign-up, login or server. No reading leaves your '
            'device.',
      ),
      LegalSection(
        title: 'Intellectual property',
        body:
            'The app, the Spectra name and the interface belong to '
            '${Contact.owner}. Third-party libraries follow their own '
            'licenses, listed in About.',
      ),
      LegalSection(
        title: 'Limitation of liability',
        body:
            'The app is provided as is. There is no guarantee that every '
            'reading is available or exact, nor liability for decisions made '
            'based on them.',
      ),
      LegalSection(
        title: 'Changes to these terms',
        body:
            'These terms may be updated. The current version and date are '
            'always at the top of this screen.',
      ),
      LegalSection(
        title: 'Contact',
        body: 'Questions about these terms? Write to ${Contact.email}.',
      ),
    ],
    questionsTitle: 'Questions about these terms?',
    questionsLink: 'Reach us through the Help center.',
    footer: _footer,
  );

  @override
  LegalDocument get privacy => const LegalDocument(
    title: 'Privacy policy',
    meta: _meta,
    intro:
        'This policy explains what data Spectra reads, why, and what happens '
        'to it. In one sentence: nothing leaves your device.',
    summaryTitle: 'In short',
    summary: [
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Nothing leaves the phone',
        body: 'Readings are taken and shown only on your device.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'No data collected',
        body: 'No account, no ads and no usage analytics.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'You decide',
        body: 'Permissions are optional and can be revoked anytime.',
      ),
    ],
    sections: [
      LegalSection(
        title: 'Who is responsible',
        body:
            'Spectra is developed and maintained by ${Contact.owner}, who is '
            'responsible for this policy. Contact: ${Contact.email}.',
      ),
      LegalSection(
        title: 'Data the app reads',
        body:
            'Device information such as processor, memory, storage, battery, '
            'display, cameras, sensors, network and system. Reading happens '
            'on the device, while you use the app and, on Android with the '
            'background history on, every 10 seconds even when the app is '
            'closed.',
      ),
      LegalSection(
        title: 'Data the app does not collect',
        body:
            'Spectra does not collect name, e-mail, contacts, messages, '
            'calls, photos or location. There is no account, no ads and no '
            'analytics tools.',
      ),
      LegalSection(
        title: 'Permissions and why',
        body:
            'Location: Android only gives the Wi-Fi network name to apps with '
            'this access. Phone: needed to show the mobile network type (2G '
            'to 5G). Both are optional.',
      ),
      LegalSection(
        title: 'Storage',
        body:
            'The app keeps your preferences on the device, such as theme and '
            'language. On Android, the background history records CPU, GPU, '
            'memory, battery and temperatures every 10 seconds and keeps the '
            'last 70 minutes in a private app file that no other app reads '
            'and that never leaves the phone. You can turn it off in '
            'Settings, under Data, or with the Stop button in the '
            'notification. The iPhone keeps no history. Everything is erased '
            'when you uninstall the app.',
      ),
      LegalSection(
        title: 'Sharing',
        body:
            'No data is sent, sold or shared with third parties. The app does '
            'not talk to servers.',
      ),
      LegalSection(
        title: 'Children',
        body:
            'The app is not aimed at children and does not collect data from '
            'anyone, of any age.',
      ),
      LegalSection(
        title: 'Your rights',
        body:
            'You can deny or revoke permissions at any time in the system '
            'settings and erase the preferences by uninstalling the app.',
      ),
      LegalSection(
        title: 'Changes',
        body:
            'If this policy changes, the new version and date appear at the '
            'top of this screen.',
      ),
      LegalSection(
        title: 'Contact',
        body: 'Questions about privacy? Write to ${Contact.email}.',
      ),
    ],
    questionsTitle: 'Questions about this policy?',
    questionsLink: 'Reach us through the Help center.',
    footer: _footer,
  );
}
