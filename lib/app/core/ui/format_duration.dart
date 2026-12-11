/// Formata minutos como "3h", "1h 30min" ou "45min".
String formatMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}min';
  if (m == 0) return '${h}h';
  return '${h}h ${m}min';
}

/// Converte horas digitadas ("1,5", "1.5", "2") em minutos; null se inválido.
int? parseHoursToMinutes(String text) {
  final hours = double.tryParse(text.trim().replaceAll(',', '.'));
  if (hours == null || hours < 0) return null;
  return (hours * 60).round();
}
