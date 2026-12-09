import 'package:material_ui/material_ui.dart';

import '../legal_strings.dart';
import '../widgets/legal_document_view.dart';

/// The privacy screen. Navigation comes in as callbacks.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({
    super.key,
    required this.onBack,
    required this.onOpenHelp,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenHelp;

  @override
  Widget build(BuildContext context) => LegalDocumentView(
    document: LegalStrings.of(context).privacy,
    onBack: onBack,
    onOpenHelp: onOpenHelp,
  );
}
