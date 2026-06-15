class HijriDate {
  final int year;
  final int month;
  final int day;

  const HijriDate({required this.year, required this.month, required this.day});

  String get monthName => _months[month - 1];
  String get monthNameAr => _monthsAr[month - 1];

  @override
  String toString() => '$day $monthName $year AH';

  static const _months = [
    'Muharram', 'Safar', 'Rabi\' al-Awwal', 'Rabi\' al-Thani',
    'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Sha\'ban',
    'Ramadan', 'Shawwal', 'Dhu al-Qi\'dah', 'Dhu al-Hijjah',
  ];

  static const _monthsAr = [
    'المحرم', 'صفر', 'ربيع الأول', 'ربيع الثاني',
    'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان',
    'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
  ];
}

class HijriConverter {
  HijriConverter._();

  static HijriDate fromGregorian(DateTime gregorian) {
    int y = gregorian.year;
    int m = gregorian.month;
    int d = gregorian.day;

    if (y > 1582 || (y == 1582 && m > 10) || (y == 1582 && m == 10 && d > 14)) {
      final jd = _gregorianToJd(y, m, d);
      return _jdToHijri(jd);
    }
    return HijriDate(year: 0, month: 1, day: 1);
  }

  static int _gregorianToJd(int year, int month, int day) {
    final a = (14 - month) ~/ 12;
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;
    return day + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
  }

  static HijriDate _jdToHijri(int jd) {
    int l = jd - 1948440 + 10632;
    int n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    int j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l - ((30 - j) ~/ 15) * ((17719 * j ~/ 2) - (j ~/ 2) * 17719 - 8854);
    final month = 12 * (j + 2) ~/ 367 + 1;
    final day = l - (30 * month - 29) ~/ 1;
    final year = 30 * n + j - 30;

    return HijriDate(year: year, month: month, day: day);
  }
}
