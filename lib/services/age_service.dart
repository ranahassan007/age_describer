// Note: functions that return text return a translation KEY.
// Screens turn the key into the chosen language with tr(context, key).

/// Returns the translation key describing the life stage for an age.
String describeAgeKey(int age) {
  if (age < 0) return 'age_negative';
  if (age <= 2) return 'age_baby';
  if (age <= 12) return 'age_child';
  if (age <= 19) return 'age_teen';
  if (age <= 39) return 'age_young_adult';
  if (age <= 59) return 'age_middle';
  if (age <= 120) return 'age_senior';
  return 'age_impossible';
}

// ---------- Formatting helpers ----------

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// 1234567 -> 1,234,567
String formatNumber(int n) => n
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

// ---------- Birth details ----------

/// Key for the weekday: wd1 = Monday ... wd7 = Sunday.
String weekdayKey(DateTime d) => 'wd${d.weekday}';

/// Key for the zodiac sign: z0 = Capricorn ... z11 = Sagittarius.
String zodiacKey(DateTime d) {
  // Last day of each month that still belongs to the earlier sign.
  const cutoffs = [19, 18, 20, 19, 20, 20, 22, 22, 22, 22, 21, 21];
  final i = d.month - 1;
  final index = d.day <= cutoffs[i] ? i : (i + 1) % 12;
  return 'z$index';
}

/// Key for the approximate generation by birth year.
String generationKey(int year) {
  if (year >= 2013) return 'gen_alpha';
  if (year >= 1997) return 'gen_z';
  if (year >= 1981) return 'gen_millennial';
  if (year >= 1965) return 'gen_x';
  if (year >= 1946) return 'gen_boomer';
  return 'gen_silent';
}

// ---------- Date differences ----------

class DateDiff {
  final int years;
  final int months;
  final int days;
  final int totalDays;

  const DateDiff({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
  });
}

/// Difference between two dates (from must be earlier than or equal to to).
DateDiff _difference(DateTime from, DateTime to) {
  // UTC dates avoid daylight-saving errors when counting days.
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);

  int years = b.year - a.year;
  int months = b.month - a.month;
  int days = b.day - a.day;

  if (days < 0) {
    months -= 1;
    days += DateTime.utc(b.year, b.month, 0).day; // days in previous month
  }
  if (months < 0) {
    years -= 1;
    months += 12;
  }

  return DateDiff(
    years: years,
    months: months,
    days: days,
    totalDays: b.difference(a).inDays,
  );
}

/// Gap between any two dates, whichever order they are given in.
DateDiff compareDates(DateTime a, DateTime b) =>
    a.isBefore(b) ? _difference(a, b) : _difference(b, a);

// ---------- Exact age ----------

class AgeResult {
  final int years;
  final int months;
  final int days;
  final int totalMonths;
  final int totalWeeks;
  final int totalDays;
  final int totalHours;
  final int daysToNextBirthday;

  const AgeResult({
    required this.years,
    required this.months,
    required this.days,
    required this.totalMonths,
    required this.totalWeeks,
    required this.totalDays,
    required this.totalHours,
    required this.daysToNextBirthday,
  });
}

/// Calculates the exact age from a date of birth up to today.
AgeResult calculateAge(DateTime birthDate) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final dob = DateTime.utc(birthDate.year, birthDate.month, birthDate.day);
  final diff = _difference(dob, today);

  var nextBirthday = DateTime.utc(today.year, dob.month, dob.day);
  if (nextBirthday.isBefore(today)) {
    nextBirthday = DateTime.utc(today.year + 1, dob.month, dob.day);
  }

  return AgeResult(
    years: diff.years,
    months: diff.months,
    days: diff.days,
    totalMonths: diff.years * 12 + diff.months,
    totalWeeks: diff.totalDays ~/ 7,
    totalDays: diff.totalDays,
    totalHours: diff.totalDays * 24,
    daysToNextBirthday: nextBirthday.difference(today).inDays,
  );
}

// ---------- Birthdays ----------

/// Days left until the next birthday (0 = today).
int daysUntilBirthday(DateTime birthDate) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  var next = DateTime.utc(today.year, birthDate.month, birthDate.day);
  if (next.isBefore(today)) {
    next = DateTime.utc(today.year + 1, birthDate.month, birthDate.day);
  }
  return next.difference(today).inDays;
}

/// The age the person turns on their next birthday.
int turningAge(DateTime birthDate) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final next = DateTime.utc(today.year, birthDate.month, birthDate.day);
  final year = next.isBefore(today) ? today.year + 1 : today.year;
  return year - birthDate.year;
}
