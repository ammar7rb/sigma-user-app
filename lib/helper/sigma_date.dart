/// "2026/11/27 · 16:37" in local time, kept left to right inside Arabic text.
/// Values that are not dates are returned unchanged.
String sigmaDate(Object? value, {bool time = true}) {
  final parsed = DateTime.tryParse('${value ?? ''}')?.toLocal();
  if (parsed == null) return '${value ?? ''}';
  String two(int number) => number.toString().padLeft(2, '0');
  var text = '${parsed.year}/${two(parsed.month)}/${two(parsed.day)}';
  if (time) text += ' · ${two(parsed.hour)}:${two(parsed.minute)}';
  return '\u2066$text\u2069';
}
