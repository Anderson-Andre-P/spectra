import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/strings/common_strings.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../application/tests_list_bloc.dart';
import '../../domain/entities/device_test.dart';
import '../../domain/entities/test_run.dart';
import '../../domain/entities/tests_overview.dart';
import '../device_tests_strings.dart';
import '../widgets/test_tile.dart';
import '../widgets/tests_summary_hero.dart';

/// The body of Sistema › Testes: the summary hero with "Testar tudo", then
/// every test as a tile under its group. Reads [TestsListBloc], which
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
      TestsSummaryHero(
        overline: s.testsOverline,
        headline: s.summaryHeadline(summary.passed, summary.available),
        progress: summary.available == 0
            ? 0
            : summary.passed / summary.available,
        detail: s.summaryDetail(
          failed: summary.failed,
          last: summary.last,
          now: now,
        ),
        runAllLabel: s.testAll,
        onRunAll: first == null ? null : () => onTestAll(first),
      ),
      for (final group in TestGroup.values) ...[
        Semantics(
          header: true,
          child: Text(
            s.group(group).toUpperCase(),
            style: AppTypography.testGroup.copyWith(color: c.textMuted),
          ),
        ),
        ..._rows(s, [
          for (final t in DeviceTest.values)
            if (t.group == group) t,
        ]),
      ],
    ];
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.x2l,
      ),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) => children[i],
    );
  }

  /// The tiles of one group, two to a row.
  Iterable<Widget> _rows(DeviceTestsStrings s, List<DeviceTest> tests) sync* {
    for (var i = 0; i < tests.length; i += 2) {
      yield IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _tile(s, tests[i])),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: i + 1 < tests.length
                  ? _tile(s, tests[i + 1])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
  }

  Widget _tile(DeviceTestsStrings s, DeviceTest t) {
    final run = overview.runs[t];
    if (!overview.capabilities.isAvailable(t)) {
      return TestTile(
        key: TestsListPage.rowKey(t),
        title: s.name(t),
        badge: TestBadge.unavailable,
        badgeLabel: s.unavailable,
        semanticsHint: s.unavailableDetail,
      );
    }
    final result = run?.result;
    return TestTile(
      key: TestsListPage.rowKey(t),
      title: s.name(t),
      badge: switch (result) {
        TestResult.passed => TestBadge.passed,
        TestResult.failed => TestBadge.failed,
        TestResult.skipped || null => TestBadge.notTested,
      },
      badgeLabel: switch (result) {
        TestResult.passed || TestResult.failed => s.badge(result),
        TestResult.skipped || null => s.testPill,
      },
      semanticsHint: s.rowDetail(run, now),
      onTap: () => onOpen(t),
    );
  }
}
