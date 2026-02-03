import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sales_bets/core/theme/app_colors.dart';
import 'package:sales_bets/core/theme/app_text_styles.dart';
import 'package:sales_bets/features/teams/domain/entities/team.dart';

/// A bar chart widget showing team performance metrics using fl_chart.
///
/// Displays bars for challenges won, challenges participated,
/// and revenue generated (scaled) with appropriate labels.
class TeamStatsChart extends StatelessWidget {
  const TeamStatsChart({
    super.key,
    required this.team,
    this.height = 220,
  });

  /// The team whose stats to chart.
  final Team team;

  /// Height of the chart area.
  final double height;

  @override
  Widget build(BuildContext context) {
    final stats = team.stats;

    // Compute the max value for the Y axis so bars scale nicely.
    final maxVal = [
      stats.totalChallengesParticipated.toDouble(),
      stats.totalChallengesWon.toDouble(),
      stats.winRate,
      stats.revenueGenerated / 10000, // Scale revenue down for display.
    ].reduce((a, b) => a > b ? a : b);

    final effectiveMax = maxVal == 0 ? 10.0 : maxVal * 1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Performance Overview',
          style: AppTextStyles.heading4,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: height,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: effectiveMax,
              minY: 0,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) =>
                      AppColors.surfaceLight,
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  tooltipMargin: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final labels = [
                      'Participated',
                      'Won',
                      'Win Rate',
                      'Revenue',
                    ];
                    final values = [
                      '${stats.totalChallengesParticipated}',
                      '${stats.totalChallengesWon}',
                      '${stats.winRate.toStringAsFixed(1)}%',
                      _formatRevenue(stats.revenueGenerated),
                    ];
                    return BarTooltipItem(
                      '${labels[groupIndex]}\n${values[groupIndex]}',
                      AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (value, meta) {
                      const labels = [
                        'Played',
                        'Won',
                        'Win %',
                        'Rev',
                      ];
                      final index = value.toInt();
                      if (index < 0 || index >= labels.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[index],
                          style: AppTextStyles.caption.copyWith(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: effectiveMax / 4,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: AppColors.border.withValues(alpha: 0.3),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: [
                _buildBar(
                  0,
                  stats.totalChallengesParticipated.toDouble(),
                  AppColors.info,
                ),
                _buildBar(
                  1,
                  stats.totalChallengesWon.toDouble(),
                  AppColors.primary,
                ),
                _buildBar(
                  2,
                  stats.winRate,
                  AppColors.gold,
                ),
                _buildBar(
                  3,
                  stats.revenueGenerated / 10000,
                  AppColors.secondary,
                ),
              ],
            ),
            duration: const Duration(milliseconds: 300),
          ),
        ),

        // Legend row
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _legendItem('Participated', AppColors.info),
            _legendItem('Won', AppColors.primary),
            _legendItem('Win Rate', AppColors.gold),
            _legendItem('Revenue', AppColors.secondary),
          ],
        ),
      ],
    );
  }

  BarChartGroupData _buildBar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 28,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            color: AppColors.surfaceLight,
          ),
        ),
      ],
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(fontSize: 11),
        ),
      ],
    );
  }

  String _formatRevenue(double revenue) {
    if (revenue >= 1000000) {
      return '\$${(revenue / 1000000).toStringAsFixed(1)}M';
    } else if (revenue >= 1000) {
      return '\$${(revenue / 1000).toStringAsFixed(1)}K';
    }
    return '\$${revenue.toStringAsFixed(0)}';
  }
}
