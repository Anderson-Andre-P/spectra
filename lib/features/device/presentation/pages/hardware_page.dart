import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_list_tile.dart';
import '../../domain/entities/device_overview.dart';
import '../device_strings.dart';
import '../hardware_summaries.dart';
import '../widgets/section_view.dart';

/// The parts of the phone the hardware tab opens.
enum HardwarePart {
  cpu(DeviceStrings.cpu, Icons.memory),
  gpu(DeviceStrings.gpu, Icons.tune),
  memory(DeviceStrings.memory, Icons.layers_outlined),
  storage(DeviceStrings.storage, Icons.storage),
  battery(DeviceStrings.battery, Icons.bolt),
  display(DeviceStrings.display, Icons.smartphone),
  camera(DeviceStrings.camera, Icons.photo_camera_outlined),
  thermal(DeviceStrings.thermal, Icons.thermostat);

  const HardwarePart(this.title, this.icon);

  final String title;
  final IconData icon;

  String? summary(DeviceOverview o) => switch (this) {
    cpu => HardwareSummaries.cpu(o),
    gpu => HardwareSummaries.gpu(o),
    memory => HardwareSummaries.memory(o),
    storage => HardwareSummaries.storage(o),
    battery => HardwareSummaries.battery(o),
    display => HardwareSummaries.display(o),
    camera => HardwareSummaries.camera(o),
    thermal => HardwareSummaries.thermal(o),
  };
}

/// Hardware tab: every part of the phone, with a line of what it reports.
class HardwarePage extends StatelessWidget {
  const HardwarePage({super.key, required this.onOpen});

  final ValueChanged<HardwarePart> onOpen;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Text(
              DeviceStrings.hardwareTitle,
              style: AppTypography.heading.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: SectionView<DeviceOverview>(
              pausable: false,
              builder: (context, overview, _) => ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.x2l,
                ),
                itemCount: HardwarePart.values.length,
                separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) {
                  final part = HardwarePart.values[i];
                  return AppCard(
                    key: ValueKey(part),
                    padding: EdgeInsets.zero,
                    child: AppListTile(
                      leading: AppIconBox(icon: part.icon),
                      title: part.title,
                      subtitle: part.summary(overview),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => onOpen(part),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
