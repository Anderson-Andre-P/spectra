import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/units.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_hero_card.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../domain/entities/camera_info.dart';
import '../device_strings.dart';
import '../widgets/detail_page.dart';
import '../widgets/lens_card.dart';

/// Cameras: one card per lens, then what the camera system supports.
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

  static const _accents = [
    AppAccent.blue,
    AppAccent.violet,
    AppAccent.green,
    AppAccent.sky,
  ];

  /// `f/1,68 · 6,9 mm · 84°`: what the lens shoots with, when the phone says.
  static String lensDetail(DeviceStrings s, CameraLens lens) => [
    ?(lens.aperture == null
        ? null
        : 'f/${formatDecimal(lens.aperture!, digits: 2)}'),
    ?(lens.focalLengthMm == null
        ? null
        : s.millimeters(formatDecimal(lens.focalLengthMm!))),
    ?(lens.fieldOfViewDeg == null
        ? null
        : s.degrees(formatDecimal(lens.fieldOfViewDeg!, digits: 0))),
  ].join(' · ');

  /// How a rear lens is called: the main one, then by how wide it sees
  /// against it (35 mm equivalent focal length), else its number.
  static String rearName(
    DeviceStrings s,
    CameraLens lens,
    CameraLens? main,
    int number,
  ) {
    if (lens == main) return s.main;
    final (eq, mainEq) = (lens.focalLength35Mm, main?.focalLength35Mm);
    if (eq == null || mainEq == null || mainEq <= 0) return s.back(number);
    final ratio = eq / mainEq;
    if (ratio < .7) return s.ultrawide;
    if (ratio > 1.7) return s.telephoto;
    return s.back(number);
  }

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
        final fronts = [
          for (final c in info.cameras)
            if (c.facing == 'front') c,
        ];
        final main = info.main;
        final level = levelLabel(s, main?.hardwareLevel);
        Widget lensCard(String name, CameraLens lens, AppAccent accent) {
          final mp = lens.megapixels;
          final detail = lensDetail(s, lens);
          return LensCard(
            name: name,
            megapixels: mp == null
                ? DeviceStrings.unavailable
                : formatDecimal(mp, digits: mp % 1 == 0 ? 0 : 1),
            megapixelsUnit: DeviceStrings.megapixels,
            accent: accent,
            detail: detail.isEmpty ? null : detail,
            chips: [
              if (lens.hasOis ?? false) s.ois,
              ?switch (lens.hasAutofocus) {
                true => s.autofocus,
                false => s.fixedFocus,
                null => null,
              },
              if (lens.hasFlash ?? false) s.flash,
              if (lens.hasRaw ?? false) s.raw,
              ?lens.maxVideo,
            ],
            semanticLabel: [name, lensSummary(s, lens)].join(', '),
          );
        }

        return [
          AppHeroCard(
            overline: s.camerasCount(back.length + fronts.length),
            value: '${back.length}',
            unit: s.rearCameras,
            detail: [
              if (fronts.isNotEmpty) s.frontCameras(fronts.length),
              if (main?.hardwareLevel != null)
                s.camera2Level(level.toUpperCase()),
            ].join(' · '),
            tone: AppHeroTone.night,
          ),
          for (var i = 0; i < back.length; i++)
            lensCard(
              rearName(s, back[i], main, i + 1),
              back[i],
              _accents[i % _accents.length],
            ),
          for (final front in fronts) lensCard(s.front, front, AppAccent.amber),
          AppSectionCard(
            title: s.camera2Api,
            children: [
              AppChipWrap(
                chips: [
                  AppChip(label: s.hardwareLevel(level)),
                  if (info.hasRaw) AppChip(label: s.raw),
                  if (main?.maxVideo case final video?) AppChip(label: video),
                  if (info.hasHdr) AppChip(label: s.hdrCapture),
                  if (info.hasManualSensor) AppChip(label: s.manualSensor),
                  if (info.hasBurst) AppChip(label: s.burst),
                  if (info.hasFlash) AppChip(label: s.flash),
                ],
              ),
            ],
          ),
        ];
      },
    );
  }
}
