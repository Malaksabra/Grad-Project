import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../Home/home_style.dart';
import '../data/report_data_source.dart';
import '../follow_up_style.dart';
import '../follow_up_texts.dart';
import '../logic/monthly_report.dart';

/// The basic monthly report: the stars of the month and how each section
/// went compared with the month before (requirements 11.2 and 11.6). The
/// parent can go back to the previous months. It works offline.
class MonthlyReportView extends StatefulWidget {
  MonthlyReportView({super.key, ReportDataSource? source, this.now})
    : source = source ?? DeviceReportDataSource();

  final ReportDataSource source;

  /// The current time. For tests only: lets a test choose the month.
  final DateTime Function()? now;

  @override
  State<MonthlyReportView> createState() => _MonthlyReportViewState();
}

class _MonthlyReportViewState extends State<MonthlyReportView> {
  ReportData? _data;
  List<DateTime> _months = const [];
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Read every time the page opens, so the report has the latest records.
  Future<void> _load() async {
    final data = await widget.source.read();
    if (!mounted) return;
    final months = MonthlyReport.availableMonths(
      data,
      (widget.now ?? DateTime.now)(),
    );
    setState(() {
      _data = data;
      _months = months;
      _shown = months.length - 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) return const _Muted(FollowUpTexts.reportLoading);

    final report = MonthlyReport.build(data, _months[_shown]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MonthSwitcher(
          month: report.month,
          onPrevious: _shown > 0 ? () => setState(() => _shown--) : null,
          onNext: _shown < _months.length - 1
              ? () => setState(() => _shown++)
              : null,
        ),
        const SizedBox(height: FollowUpStyle.spacing),
        if (!report.hasActivity)
          const _Muted(FollowUpTexts.noActivityThisMonth)
        else ...[
          _StarsBox(report: report),
          const SizedBox(height: FollowUpStyle.spacing),
          for (final summary in report.sections) _SectionTile(summary),
        ],
      ],
    );
  }
}

class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    // The back arrow follows the reading direction, so in Arabic the older
    // month is on the right.
    return Row(
      children: [
        IconButton(
          tooltip: FollowUpTexts.previousMonth,
          onPressed: onPrevious,
          icon: const Icon(Icons.arrow_back_ios_rounded),
        ),
        Expanded(
          child: Text(
            FollowUpTexts.monthTitle(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: HomeStyle.primaryText,
            ),
          ),
        ),
        IconButton(
          tooltip: FollowUpTexts.nextMonth,
          onPressed: onNext,
          icon: const Icon(Icons.arrow_forward_ios_rounded),
        ),
      ],
    );
  }
}

class _StarsBox extends StatelessWidget {
  const _StarsBox({required this.report});

  final MonthlyReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final previousStars = report.previousStars;
    final improved = [
      for (final section in report.improvedSections) section.label,
    ];

    return Container(
      padding: const EdgeInsets.all(FollowUpStyle.spacing),
      decoration: BoxDecoration(
        color: FollowUpStyle.card.background,
        borderRadius: BorderRadius.circular(FollowUpStyle.radius / 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                color: FollowUpStyle.star,
                size: 40,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  FollowUpTexts.starsThisMonth,
                  style: theme.titleMedium?.copyWith(
                    color: FollowUpStyle.card.title,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${report.stars}',
                style: theme.headlineMedium?.copyWith(
                  color: FollowUpStyle.card.title,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (previousStars == null)
            const _Muted(FollowUpTexts.firstMonth)
          else ...[
            _Muted(FollowUpTexts.previousStarsLine(previousStars)),
            const SizedBox(height: 4),
            Text(
              improved.isEmpty
                  ? FollowUpTexts.noImprovedSections
                  : FollowUpTexts.improvedLine(improved),
              style: theme.bodyLarge?.copyWith(
                color: HomeStyle.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile(this.summary);

  final SectionSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final rate = summary.rate;
    final rateLabel = summary.section.rateLabel;

    return Column(
      children: [
        const Divider(color: FollowUpStyle.divider),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.section.label,
                      style: theme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: HomeStyle.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (!summary.hasActivity)
                      const _Muted(FollowUpTexts.noPracticeInSection)
                    else ...[
                      _Muted(FollowUpTexts.sectionStars(summary.units)),
                      if (rate != null && rateLabel != null) ...[
                        _Muted(FollowUpTexts.rateLine(rateLabel, rate)),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: rate,
                            minHeight: 8,
                            backgroundColor: AppColors.track,
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              if (summary.trend != SectionTrend.noComparison) ...[
                const SizedBox(width: 12),
                _TrendChip(summary.trend),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// Every trend has an icon and a word as well as a color (requirement 18.3).
class _TrendChip extends StatelessWidget {
  const _TrendChip(this.trend);

  final SectionTrend trend;

  @override
  Widget build(BuildContext context) {
    final color = FollowUpStyle.trendColor(trend);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(FollowUpStyle.trendIcon(trend), color: color, size: 22),
        const SizedBox(width: 4),
        Text(
          FollowUpTexts.trendLabel(trend),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: FollowUpStyle.mutedText),
    );
  }
}
