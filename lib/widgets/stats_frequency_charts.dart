import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/item.dart';
import '../theme/theme_extension.dart';

class StatsFrequencyCharts extends StatelessWidget {
  final Item item;

  const StatsFrequencyCharts({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    if (item.entries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Frequency',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: context.theme.text,
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(context, 'Weekly Distribution', _buildBarChart(context)),
          const SizedBox(height: 16),
          _buildCard(context, 'Hourly Distribution', _buildRadarChart(context)),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, Widget chart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.theme.bgLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: context.theme.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(height: 200, child: chart),
        ],
      ),
    );
  }

  Widget _buildBarChart(BuildContext context) {
    final data = item.distributionByDayOfWeek;
    final maxVal = data.reduce((a, b) => a > b ? a : b).toDouble();
    // Ensure maxY is at least 1 to avoid division by zero or flat charts
    final maxY = maxVal == 0 ? 1.0 : maxVal;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            // tooltipBgColor: context.theme.bgDark, // Deprecated, check params
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                rod.toY.round().toString(),
                TextStyle(color: context.theme.bg, fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                const style = TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                );
                String text;
                switch (value.toInt()) {
                  case 0:
                    text = 'M';
                    break;
                  case 1:
                    text = 'T';
                    break;
                  case 2:
                    text = 'W';
                    break;
                  case 3:
                    text = 'T';
                    break;
                  case 4:
                    text = 'F';
                    break;
                  case 5:
                    text = 'S';
                    break;
                  case 6:
                    text = 'S';
                    break;
                  default:
                    text = '';
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 4,
                  child: Text(text, style: style),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: data.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.toDouble(),
                color: context.theme.primary,
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRadarChart(BuildContext context) {
    final data = item.distributionByHour;
    // final maxVal = data.reduce((a, b) => a > b ? a : b).toDouble();

    return RadarChart(
      RadarChartData(
        dataSets: [
          RadarDataSet(
            fillColor: context.theme.primary.withValues(alpha: 0.2),
            borderColor: context.theme.primary,
            entryRadius: 2,
            dataEntries: data
                .map((e) => RadarEntry(value: e.toDouble()))
                .toList(),
            borderWidth: 2,
          ),
        ],
        radarBackgroundColor: Colors.transparent,
        borderData: FlBorderData(show: false),
        radarBorderData: const BorderSide(color: Colors.transparent),
        titlePositionPercentageOffset: 0.2,
        titleTextStyle: const TextStyle(color: Colors.grey, fontSize: 10),
        tickCount: 1,
        ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 0),
        gridBorderData: BorderSide(color: context.theme.border, width: 1),
        tickBorderData: BorderSide(color: context.theme.border, width: 1),
        getTitle: (index, angle) {
          // Show label every 3 hours to avoid clutter
          if (index % 3 != 0) return const RadarChartTitle(text: '');
          return RadarChartTitle(text: '$index h');
        },
      ),
    );
  }
}
