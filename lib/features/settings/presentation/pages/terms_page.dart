import 'package:material_ui/material_ui.dart';

import '../legal_strings.dart';
import '../widgets/legal_document_view.dart';

/// The terms screen. Navigation comes in as callbacks.
class TermsPage extends StatelessWidget {
  const TermsPage({super.key, required this.onBack, required this.onOpenHelp});

  final VoidCallback onBack;
  final VoidCallback onOpenHelp;

  @override
  Widget build(BuildContext context) => LegalDocumentView(
    document: LegalStrings.of(context).terms,
    onBack: onBack,
    onOpenHelp: onOpenHelp,
  );
}
