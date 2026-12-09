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
  static String lensSummary(DeviceStrings s, CameraLens lens) => [
    ?(lens.megapixels == null
        ? null
        : '${formatDecimal(lens.megapixels!, digits: lens.megapixels! < 10 ? 1 : 0)} MP'),
    ?(lens.aperture == null
        ? null
        : 'f/${formatDecimal(lens.aperture!, digits: 2)}'),
    if (lens.hasOis ?? false) s.ois,
  ].join(' · ');

  static String levelLabel(DeviceStrings s, String? level) => switch (level) {
    'legacy' => s.levelLegacy,
    'limited' => s.levelLimited,
    'full' => s.levelFull,
    'level_3' => s.level3,
    'external' => s.levelExternal,
    _ => DeviceStrings.unavailable,
  };

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return DetailPage<CameraInfo>(
      title: s.camera,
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
                  back[i] == main ? s.main : s.back(i + 1),
                  lensSummary(s, back[i]),
                ),
              if (front != null) AppInfoRow(s.front, lensSummary(s, front)),
              AppInfoRow(s.maxVideo, DeviceFormat.text(video)),
              AppInfoRow(s.raw, DeviceFormat.supported(s, info.hasRaw)),
              AppInfoRow(s.flash, DeviceFormat.yesNo(s, info.hasFlash)),
              AppInfoRow(s.camera2Api, levelLabel(s, main?.hardwareLevel)),
            ],
          ),
        ];
      },
    );
  }
}
