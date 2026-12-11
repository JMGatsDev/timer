import 'package:flutter/material.dart';

/// Cores que o usuário pode escolher para um projeto.
const projectColors = <Color>[
  Color(0xFF0167B2),
  Color(0xFF00897B),
  Color(0xFF43A047),
  Color(0xFFF9A825),
  Color(0xFFEF6C00),
  Color(0xFFE53935),
  Color(0xFF8E24AA),
  Color(0xFF6D4C41),
];

String _two(int n) => n.toString().padLeft(2, '0');

String formatDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// Cor do aviso de prazo: vermelho vencido, laranja até 2 dias, cinza no resto.
Color deadlineColor(int days) => days < 0
    ? Colors.red
    : days <= 2
        ? Colors.orange.shade800
        : Colors.grey.shade700;

/// "vence hoje", "vence em 3 dias", "venceu há 2 dias".
String deadlineLabel(int days) => days == 0
    ? 'vence hoje'
    : days > 0
        ? 'vence em $days ${days == 1 ? 'dia' : 'dias'}'
        : 'venceu há ${-days} ${days == -1 ? 'dia' : 'dias'}';
