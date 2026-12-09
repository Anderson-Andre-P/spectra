import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/widgets/app_info_rows.dart';
import '../../domain/entities/camera_info.dart';
import '../device_format.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';

/// Cameras: one row per lens, then what the camera system supports.
class CameraPage extends StatelessWidget {
  const CameraPage({super.key, required this.onBack});

  final VoidCallback onBack;

  /// `50 MP · f/1.68 · OIS`.
  static String lensSummary(CameraLens lens) => [
    ?(lens.megapixels == null
        ? null
        : '${formatDecimal(lens.megapixels!, digits: lens.megapixels! < 10 ? 1 : 0)} MP'),
    ?(lens.aperture == null
        ? null
        : 'f/${formatDecimal(lens.aperture!, digits: 2)}'),
    if (lens.hasOis ?? false) DeviceStrings.ois,
  ].join(' · ');

  static String levelLabel(String? level) => switch (level) {
    'legacy' => DeviceStrings.levelLegacy,
    'limited' => DeviceStrings.levelLimited,
    'full' => DeviceStrings.levelFull,
    'level_3' => DeviceStrings.level3,
    'external' => DeviceStrings.levelExternal,
    _ => DeviceStrings.unavailable,
  };

  @override
  Widget build(BuildContext context) => DetailPage<CameraInfo>(
    title: DeviceStrings.camera,
    onBack: onBack,
    builder: (context, info, history) {
      final back = [
        for (final c in info.cameras)
          if (c.facing == 'back') c,
      ];
      final front = info.front;
      final main = info.main;
      final video = main?.maxVideo;
      return [
        AppInfoRows(
          rows: [
            for (var i = 0; i < back.length; i++)
              AppInfoRow(
                back[i] == main
                    ? DeviceStrings.main
                    : DeviceStrings.back(i + 1),
                lensSummary(back[i]),
              ),
            if (front != null)
              AppInfoRow(DeviceStrings.front, lensSummary(front)),
            AppInfoRow(DeviceStrings.maxVideo, DeviceFormat.text(video)),
            AppInfoRow(DeviceStrings.raw, DeviceFormat.supported(info.hasRaw)),
            AppInfoRow(DeviceStrings.flash, DeviceFormat.yesNo(info.hasFlash)),
            AppInfoRow(
              DeviceStrings.camera2Api,
              levelLabel(main?.hardwareLevel),
            ),
          ],
        ),
      ];
    },
  );
}
