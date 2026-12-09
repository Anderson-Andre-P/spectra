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
  cpu(Icons.memory),
  gpu(Icons.developer_board),
  memory(Icons.sd_card),
  storage(Icons.storage),
  battery(Icons.battery_std),
  display(Icons.smartphone),
  camera(Icons.photo_camera_outlined),
  thermal(Icons.thermostat);

  const HardwarePart(this.icon);

  final IconData icon;

  String title(DeviceStrings s) => switch (this) {
    cpu => s.cpu,
    gpu => s.gpu,
    memory => s.memory,
    storage => s.storage,
    battery => s.battery,
    display => s.display,
    camera => s.camera,
    thermal => s.thermal,
  };

  String? summary(DeviceStrings s, DeviceOverview o) => switch (this) {
    cpu => HardwareSummaries.cpu(s, o),
    gpu => HardwareSummaries.gpu(s, o),
    memory => HardwareSummaries.memory(s, o),
    storage => HardwareSummaries.storage(s, o),
    battery => HardwareSummaries.battery(s, o),
    display => HardwareSummaries.display(s, o),
    camera => HardwareSummaries.camera(s, o),
    thermal => HardwareSummaries.thermal(s, o),
  };
}

/// Hardware tab: every part of the phone, with a line of what it reports.
class HardwarePage extends StatelessWidget {
  const HardwarePage({super.key, required this.onOpen});

  final ValueChanged<HardwarePart> onOpen;

  @override
  Widget build(BuildContext context) {
    final s = DeviceStrings.of(context);
    return Scaffold(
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
                s.hardwareTitle,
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
                        title: part.title(s),
                        subtitle: part.summary(s, overview),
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
}
