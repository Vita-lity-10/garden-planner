/// Допоміжні функції для тексту: дати, площа, відмінювання слів.
class Fmt {
  Fmt._();

  static const List<String> _weekdays = [
    'Понеділок',
    'Вівторок',
    'Середа',
    'Четвер',
    'Пʼятниця',
    'Субота',
    'Неділя',
  ];

  static const List<String> _months = [
    'січня',
    'лютого',
    'березня',
    'квітня',
    'травня',
    'червня',
    'липня',
    'серпня',
    'вересня',
    'жовтня',
    'листопада',
    'грудня',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// «Понеділок, 18 травня 2026»
  static String longDate(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

  /// «18 травня 2026»
  static String dayTitle(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// «18.05.2026»
  static String shortDate(DateTime d) =>
      '${_two(d.day)}.${_two(d.month)}.${d.year}';

  /// «08:00»
  static String time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// «18.05.2026 о 08:00»
  static String dateTime(DateTime d) => '${shortDate(d)} о ${time(d)}';

  /// 12.0 -> «12», 12.5 -> «12,5»
  static String area(double value) {
    if (value == value.truncateToDouble()) return value.toInt().toString();
    return value.toString().replaceAll('.', ',');
  }

  /// Вибирає форму слова: 1 ділянка, 2 ділянки, 5 ділянок.
  static String plural(int n, String one, String few, String many) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }

  /// «3 рослини»
  static String count(int n, String one, String few, String many) =>
      '$n ${plural(n, one, few, many)}';
}
