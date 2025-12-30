import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ExpensePieChart extends StatelessWidget {
  final Map<String, double> categoryTotals;

  const ExpensePieChart({super.key, required this.categoryTotals});

  @override
  Widget build(BuildContext context) {
    if (categoryTotals.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('Harcama verisi yok')),
      );
    }

    final List<PieChartSectionData> sections = [];
    final colors = [
      Colors.redAccent,
      Colors.greenAccent,
      Colors.orangeAccent,
      Colors.purpleAccent,
      Colors.blueAccent,
    ];

    int i = 0;
    categoryTotals.forEach((category, amount) {
      final isLarge = i == 0; // Just for demo style
      final radius = isLarge ? 60.0 : 50.0;

      sections.add(
        PieChartSectionData(
          color: colors[i % colors.length],
          value: amount,
          title: '${amount.toStringAsFixed(0)}₺',
          radius: radius,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
      i++;
    });

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 40,
          sectionsSpace: 2,
        ),
      ),
    );
  }
}
