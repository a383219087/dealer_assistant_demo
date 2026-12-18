import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../data/mock_reports.dart';
import 'common.dart';

const _palette = [
  kAccent,
  Color(0xFF2F6B4F),
  Color(0xFFC49A3C),
  Color(0xFF5B7C99),
  Color(0xFF8B5E3C),
];

class ReportLineChart extends StatelessWidget {
  final List<SeriesPoint> seriesA;
  final List<SeriesPoint>? seriesB;
  final String nameA;
  final String? nameB;

  const ReportLineChart({
    super.key,
    required this.seriesA,
    this.seriesB,
    required this.nameA,
    this.nameB,
  });

  @override
  Widget build(BuildContext context) {
    final maxY = [
      ...seriesA.map((e) => e.value),
      ...?seriesB?.map((e) => e.value),
    ].fold<double>(0, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY * 1.25 + 1,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: kMuted.withValues(alpha: 0.15), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10, color: kMuted)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, _) {
                      final i = v.toInt();
                      if (i < 0 || i >= seriesA.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(seriesA[i].label, style: const TextStyle(fontSize: 10, color: kMuted)),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                _line(seriesA, kAccent),
                if (seriesB != null) _line(seriesB!, const Color(0xFF5B7C99)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          children: [
            _legend(kAccent, nameA),
            if (nameB != null) _legend(const Color(0xFF5B7C99), nameB!),
          ],
        ),
      ],
    );
  }

  LineChartBarData _line(List<SeriesPoint> pts, Color color) {
    return LineChartBarData(
      spots: [for (var i = 0; i < pts.length; i++) FlSpot(i.toDouble(), pts[i].value)],
      isCurved: true,
      color: color,
      barWidth: 3,
      dotData: const FlDotData(show: true),
      belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.12)),
    );
  }

  Widget _legend(Color c, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12, color: kMuted)),
      ],
    );
  }
}

class ReportPieChart extends StatelessWidget {
  final List<SliceItem> slices;
  final String title;

  const ReportPieChart({super.key, required this.slices, required this.title});

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) return const SizedBox.shrink();
    final total = slices.fold<double>(0, (a, b) => a + b.value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          height: 160,
          child: Row(
            children: [
              Expanded(
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 36,
                    sections: [
                      for (var i = 0; i < slices.length; i++)
                        PieChartSectionData(
                          color: _palette[i % _palette.length],
                          value: slices[i].value,
                          title: '${((slices[i].value / total) * 100).round()}%',
                          titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700),
                          radius: 48,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slices.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(width: 8, height: 8, color: _palette[i % _palette.length]),
                          const SizedBox(width: 6),
                          Text('${slices[i].label} ${slices[i].value}', style: const TextStyle(fontSize: 12, color: kInk)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ReportBarChart extends StatelessWidget {
  final List<SeriesPoint> bars;
  final String title;

  const ReportBarChart({super.key, required this.bars, required this.title});

  @override
  Widget build(BuildContext context) {
    final maxY = bars.map((e) => e.value).fold<double>(0, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: maxY * 1.25 + 1,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: kMuted.withValues(alpha: 0.15), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10, color: kMuted)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, _) {
                      final i = v.toInt();
                      if (i < 0 || i >= bars.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(bars[i].label, style: const TextStyle(fontSize: 10, color: kMuted)),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < bars.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: bars[i].value,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        color: _palette[i % _palette.length],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
