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
    final excess = math.max(0, totalTask - projectEstimate * 60);
    // rótulo só em fatia com pelo menos 8% do anel, senão fica espremido
    final whole = math.max(totalTask + residual, 1);
    bool fits(int value) => value / whole >= 0.08;
    final theme = Theme.of(context);
    // tamanho fixo: o anel não depende da largura de quem o contém
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PieChart(
            PieChartData(
              centerSpaceRadius: 62,
              sectionsSpace: 2,
              sections: [
                PieChartSectionData(
                  value: totalTask.toDouble(),
                  color: theme.primaryColorLight,
                  radius: 34,
                  showTitle: fits(totalTask),
                  title: _label(totalTask),
                  titleStyle: _titleStyle,
                ),
                PieChartSectionData(
                  value: residual.toDouble(),
                  color: theme.primaryColor,
                  radius: 34,
                  showTitle: fits(residual),
                  title: _label(residual),
                  titleStyle: _titleStyle,
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${projectEstimate}h',
                  style: TextStyle(
                      fontSize: 25,
                      color: theme.primaryColor,
                      fontWeight: FontWeight.bold),
                ),
                if (excess > 0)
                  Text(
                    '+${_label(excess)} acima',
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
