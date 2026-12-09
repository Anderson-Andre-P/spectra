import 'package:equatable/equatable.dart';

/// How the app picks its colours: follow the phone or force one.
enum ThemeChoice { system, light, dark }

/// The app language: follow the phone or force one of the supported ones.
enum LanguageChoice { system, ptBr, enUs, es }

/// What the person chose in Settings. Both default to following the phone.
final class AppPreferences extends Equatable {
  const AppPreferences({
    this.theme = ThemeChoice.system,
    this.language = LanguageChoice.system,
  });

  final ThemeChoice theme;
  final LanguageChoice language;

  @override
  List<Object?> get props => [theme, language];
}
