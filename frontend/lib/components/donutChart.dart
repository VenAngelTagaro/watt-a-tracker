import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DonutChart extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final double size;

  const DonutChart({
    super.key,
    required this.values,
    required this.colors,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: PieChart(
        PieChartData(
          sectionsSpace: 0,
          centerSpaceRadius: 34,
          sections: [
            for (int i = 0; i < values.length; i++)
              PieChartSectionData(
                value: values[i],
                color: colors[i],
                radius: 24,
                showTitle: true,
              ),
          ],
        ),
      ),
    );
  }
}
