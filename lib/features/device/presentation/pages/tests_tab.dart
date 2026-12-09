import '../../../../core/widgets/app_info_rows.dart';
import '../../domain/entities/capability_tests.dart';
import '../device_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

import 'package:material_ui/material_ui.dart';

/// What the phone reports it can do.
class TestsTab extends StatelessWidget {
  const TestsTab({super.key});

  static String check(DeviceStrings s, bool? v) => switch (v) {
    true => s.passed,
    false => s.missing,
    null => s.notTested,
  };

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return SectionView<CapabilityTests>(
      builder: (context, t, _) {
        final points = t.multitouchPoints;
        return TabList([
          AppInfoRows(
            rows: [
              AppInfoRow(s.testDisplay, check(s, t.display)),
              AppInfoRow(
                s.testMultitouch,
                points == null
                    ? s.notTested
                    : points <= 0
                    ? s.missing
                    : '${s.points(points)} · ${s.passed}',
              ),
              AppInfoRow(s.testFlashlight, check(s, t.flashlight)),
              AppInfoRow(s.testLoudspeaker, check(s, t.loudspeaker)),
              AppInfoRow(s.testMicrophone, check(s, t.microphone)),
              AppInfoRow(s.testProximity, check(s, t.proximity)),
              AppInfoRow(s.testLightSensor, check(s, t.lightSensor)),
              AppInfoRow(s.testVibration, check(s, t.vibration)),
              AppInfoRow(s.testFingerprint, check(s, t.fingerprint)),
              AppInfoRow(s.testVolumeButtons, check(s, t.volumeButtons)),
            ],
          ),
        ]);
      },
    );
  }
}
