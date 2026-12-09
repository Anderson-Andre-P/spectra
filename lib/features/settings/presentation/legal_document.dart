import 'package:flutter/widgets.dart';

/// One highlighted point of a document's summary card.
class LegalPoint {
  const LegalPoint({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

/// One numbered section of a legal document.
class LegalSection {
  const LegalSection({required this.title, required this.body});

  final String title;
  final String body;
}

/// A legal screen's content: plain data, already in the user's language.
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.meta,
    required this.intro,
    required this.summaryTitle,
    required this.summary,
    required this.sections,
    required this.questionsTitle,
    required this.questionsLink,
    required this.footer,
  });

  final String title;
  final String meta;
  final String intro;
  final String summaryTitle;
  final List<LegalPoint> summary;
  final List<LegalSection> sections;
  final String questionsTitle;
  final String questionsLink;
  final String footer;
}
