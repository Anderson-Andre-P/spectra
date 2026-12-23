import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_accents.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../domain/utils/weekly_uptime.dart';
import '../device_strings.dart';
import '../system_strings.dart';

/// The uptime card of the System tab: the time since boot as the headline and
/// seven daily bars (the hours the phone was up each day, counted from the
/// last restart; earlier days stay empty).
class UptimeWeekCard extends StatelessWidget {
  const UptimeWeekCard({super.key, required this.uptime, required this.now});

  /// Time since boot, `null` when the phone does not say.
  final Duration? uptime;

  /// The clock the days are counted against.
  final DateTime now;

  static ValueKey<String> barKey(int index) => ValueKey('uptime-bar-$index');

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    final t = SystemStrings.of(context);
    final c = context.colors;
    final up = uptime;
    final week = up == null ? null : weeklyUptime(now: now, uptime: up);
    final initials = t.weekdayInitials.split('');
    final fill = c.accents.of(AppAccent.emerald).solid;
    final label = up == null ? DeviceStrings.unavailable : formatUptime(up);
    return Semantics(
      container: true,
      label: '${s.uptime}: $label. ${t.uptimeCaption}',
      excludeSemantics: true,
      child: AppSectionCard(
        title: s.uptime,
        trailing: label,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                SizedBox(
                  width: AppSizes.uptimeColumn,
                  child: Column(
                    children: [
                      Container(
                        width: AppSizes.uptimeBar,
                        height: AppSizes.uptimeTrack,
                        decoration: BoxDecoration(
                          color: c.track,
                          borderRadius: AppRadius.brXs,
                        ),
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          key: barKey(i),
                          heightFactor: week == null ? 0 : week[i].fraction,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: fill,
                              borderRadius: AppRadius.brXs,
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.xsPlus),
                      Text(
                        week == null
                            ? ''
                            : initials[(week[i].day.weekday - 1) % 7],
                        style: AppTypography.miniLabel.copyWith(
                          color: c.textMuted,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Text(
            t.uptimeCaption,
            style: AppTypography.chartCaption.copyWith(color: c.textMuted),
          ),
        ],
      ),
    );
  }
}
