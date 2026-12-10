import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// rótulo curto para caber no anel: "2h30", "3h", "45min"
String _label(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}min';
  if (m == 0) return '${h}h';
  return '${h}h${m.toString().padLeft(2, '0')}';
}

const _titleStyle =
    TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12);

class ProjectPeiChart extends StatelessWidget {
  const ProjectPeiChart(
      {super.key, required this.projectEstimate, required this.totalTask});

  final int projectEstimate;
  final int totalTask;
  @override
  Widget build(BuildContext context) {
    // totalTask em minutos; projectEstimate em horas
    final residual = math.max(0, projectEstimate * 60 - totalTask);
    final theme = Theme.of(context);
    final screenSize = MediaQuery.of(context).size;
    return SizedBox(
      width: screenSize.width * 0.25,
      height: screenSize.height * 0.25,
      child: Stack(
        fit: StackFit.loose,
        children: [
          PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  value: totalTask.toDouble(),
                  color: theme.primaryColorLight,
                  showTitle: true,
                  title: _label(totalTask),
                  titleStyle: _titleStyle,
                ),
                PieChartSectionData(
                  value: residual.toDouble(),
                  color: theme.primaryColor,
                  showTitle: true,
                  title: _label(residual),
                  titleStyle: _titleStyle,
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Text(
              '${projectEstimate}h',
              style: TextStyle(
                  fontSize: 25,
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }
}
