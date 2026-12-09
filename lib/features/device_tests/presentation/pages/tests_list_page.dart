import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/common_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../application/tests_list_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../../domain/entities/tests_overview.dart';
import '../device_tests_strings.dart';
import '../test_icons.dart';
import '../widgets/test_actions.dart';
import '../widgets/test_row.dart';

/// The body of Sistema › Testes (frame 36): "Testar tudo", the summary
/// line, then every test under its group. Reads [TestsListBloc], which
/// keeps the rows current as test screens save results on top of it.
class TestsListPage extends StatelessWidget {
  const TestsListPage({
    super.key,
    required this.onOpen,
    required this.onTestAll,
    this.now = DateTime.now,
  });

  /// Opens one test (an available row was tapped).
  final ValueChanged<DeviceTest> onOpen;

  /// "Testar tudo": opens the first available test.
  final ValueChanged<DeviceTest> onTestAll;

  /// The clock the run dates are written against.
  final DateTime Function() now;

  static ValueKey<String> rowKey(DeviceTest test) =>
      ValueKey('test-row-${test.slug}');

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TestsListBloc, TestsListState>(
        builder: (context, state) {
          final overview = state.overview;
          if (overview != null) {
            return _List(
              overview: overview,
              now: now(),
              onOpen: onOpen,
              onTestAll: onTestAll,
            );
          }
          final s = DeviceTestsStrings.of(context);
          return switch (state.status) {
            TestsListStatus.failure => AppErrorView(
              title: s.listErrorTitle,
              message: CommonStrings.of(context).unexpectedFailure,
              retryLabel: s.tryAgain,
              onRetry: () =>
                  context.read<TestsListBloc>().add(const TestsListRefreshed()),
            ),
            _ => const AppLoadingView(),
          };
        },
      );
}

class _List extends StatelessWidget {
  const _List({
    required this.overview,
    required this.now,
    required this.onOpen,
    required this.onTestAll,
  });

  final TestsOverview overview;
  final DateTime now;
  final ValueChanged<DeviceTest> onOpen;
  final ValueChanged<DeviceTest> onTestAll;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    final summary = overview.summary;
    final first = overview.firstAvailable;
    final children = <Widget>[
      if (first != null)
        TestActionButton(
          label: s.testAll,
          icon: Icons.play_arrow,
          style: TestActionStyle.primary,
          onPressed: () => onTestAll(first),
        ),
      Text(
        s.summaryLine(
          passed: summary.passed,
          available: summary.available,
          failed: summary.failed,
          last: summary.last,
          now: now,
        ),
        style: AppTypography.caption.copyWith(color: c.textMuted),
      ),
      for (final group in TestGroup.values) ...[
        Semantics(
          header: true,
          child: Text(
            s.group(group).toUpperCase(),
            style: AppTypography.testGroup.copyWith(color: c.textMuted),
          ),
        ),
        _GroupCard(
          tests: [
            for (final t in DeviceTest.values)
              if (t.group == group) t,
          ],
          overview: overview,
          now: now,
          onOpen: onOpen,
        ),
      ],
    ];
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.x2l,
        AppSpacing.md,
        AppSpacing.x2l,
        AppSpacing.lg,
      ),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) => children[i],
    );
  }
}

/// One group's card: its rows, each but the last with a divider that starts
/// under the row's text.
class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.tests,
    required this.overview,
    required this.now,
    required this.onOpen,
  });

  final List<DeviceTest> tests;
  final TestsOverview overview;
  final DateTime now;
  final ValueChanged<DeviceTest> onOpen;

  @override
  Widget build(BuildContext context) {
    final s = DeviceTestsStrings.of(context);
    final c = context.colors;
    final indent = AppSpacing.lg + AppSizes.settingsIcon + AppSpacing.md;
    return AppCard(
      padding: const EdgeInsets.all(AppSizes.testCardInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in tests.indexed)
            Stack(
              children: [
                _row(s, t),
                if (i < tests.length - 1)
                  Positioned(
                    left: indent,
                    right: 0,
                    bottom: 0,
                    child: Opacity(
                      opacity: overview.capabilities.isAvailable(t)
                          ? 1
                          : AppOpacity.disabledRow,
                      child: SizedBox(
                        height: AppSizes.hairline,
                        child: ColoredBox(color: c.border),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _row(DeviceTestsStrings s, DeviceTest t) {
    final run = overview.runs[t];
    if (!overview.capabilities.isAvailable(t)) {
      return TestRow(
        key: TestsListPage.rowKey(t),
        icon: testIcon(t),
        title: s.name(t),
        subtitle: s.unavailableDetail,
        badge: TestBadge.unavailable,
        badgeLabel: s.unavailable,
      );
    }
    return TestRow(
      key: TestsListPage.rowKey(t),
      icon: testIcon(t),
      title: s.name(t),
      subtitle: s.rowDetail(run, now),
      badge: switch (run?.result) {
        TestResult.passed => TestBadge.passed,
        TestResult.failed => TestBadge.failed,
        TestResult.skipped || null => TestBadge.notTested,
      },
      badgeLabel: s.badge(run?.result),
      onTap: () => onOpen(t),
    );
  }
}
