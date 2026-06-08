import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:network_scout/models/network_reading.dart';

class ReadingGraph extends StatelessWidget {
  final List<NetworkReading> history;

  const ReadingGraph({super.key, required this.history});

  @override
  Widget build(BuildContext ctx) {
    if (history.length < 2) {
      return const SizedBox(
        height: 80,
        child: Center(
          child: Text(
            'Graph appears as you move...',
            style: TextStyle(color: Colors.white24, fontSize: 12),
          ),
        ),
      );
    }

    final spots = history.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.score.toDouble());
    }).toList();

    return SizedBox(
      height: 80,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: const Color(0xFF00E676),
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFF00E676).withOpacity(0.08),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 200),
      ),
    );
  }
}