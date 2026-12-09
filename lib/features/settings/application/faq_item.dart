import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// One help question. [id] is the same in every language.
class FaqItem extends Equatable {
  const FaqItem({
    required this.id,
    required this.icon,
    required this.question,
    required this.answer,
  });

  final String id;
  final IconData icon;
  final String question;
  final String answer;

  @override
  List<Object?> get props => [id, icon, question, answer];
}
