import '../../../../core/widgets/app_info_rows.dart';
import '../../domain/entities/capability_tests.dart';
import '../device_strings.dart';
import '../widgets/section_view.dart';
import '../widgets/tab_list.dart';

import 'package:material_ui/material_ui.dart';

/// What the phone reports it can do.
class TestsTab extends StatelessWidget {
  const TestsTab({super.key});

  static String check(bool? v) => switch (v) {
    true => DeviceStrings.passed,
    false => DeviceStrings.missing,
    null => DeviceStrings.notTested,
  };

  @override
  Widget build(BuildContext context) => SectionView<CapabilityTests>(
    builder: (context, t, _) {
      final points = t.multitouchPoints;
      return TabList([
        AppInfoRows(
          rows: [
            AppInfoRow(DeviceStrings.testDisplay, check(t.display)),
            AppInfoRow(
              DeviceStrings.testMultitouch,
              points == null
                  ? DeviceStrings.notTested
                  : points <= 0
                  ? DeviceStrings.missing
                  : '${DeviceStrings.points(points)} · ${DeviceStrings.passed}',
            ),
            AppInfoRow(DeviceStrings.testFlashlight, check(t.flashlight)),
            AppInfoRow(DeviceStrings.testLoudspeaker, check(t.loudspeaker)),
            AppInfoRow(DeviceStrings.testMicrophone, check(t.microphone)),
            AppInfoRow(DeviceStrings.testProximity, check(t.proximity)),
            AppInfoRow(DeviceStrings.testLightSensor, check(t.lightSensor)),
            AppInfoRow(DeviceStrings.testVibration, check(t.vibration)),
            AppInfoRow(DeviceStrings.testFingerprint, check(t.fingerprint)),
            AppInfoRow(DeviceStrings.testVolumeButtons, check(t.volumeButtons)),
          ],
        ),
      ]);
    },
  );
}
