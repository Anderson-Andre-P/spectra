import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/assets/app_vectors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../application/splash_bloc.dart';
import '../splash_strings.dart';

/// First screen: the brand on the primary colour, in place of the native
/// splash, until [onDone] is called.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BlocProvider(
      create: (_) => SplashBloc()..add(const SplashStarted()),
      child: BlocListener<SplashBloc, SplashState>(
        listenWhen: (_, next) => next.done,
        listener: (_, _) => onDone(),
        child: Scaffold(
          backgroundColor: c.primary,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  AppVectors.spectraMark,
                  width: AppSizes.splashMark,
                  height: AppSizes.splashMark,
                  excludeFromSemantics: true,
                ),
                SizedBox(height: AppSpacing.xl),
                Text(
                  SplashStrings.name,
                  style: AppTypography.display.copyWith(color: c.onPrimary),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  SplashStrings.of(context).tagline,
                  style: AppTypography.body.copyWith(color: c.onPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
