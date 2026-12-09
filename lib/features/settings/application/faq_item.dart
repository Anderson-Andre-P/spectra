import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// One help question. [id] is the same in every language.
class FaqItem extends Equatable {
  const FaqItem({
    required this.id,
    required this.icon,
    required this.question,
    required this.answer,
    this.keywords = const [],
  });

  final String id;
  final IconData icon;
  final String question;
  final String answer;

  /// Extra search terms, never shown.
  final List<String> keywords;

  @override
  List<Object?> get props => [id, icon, question, answer, keywords];
}
