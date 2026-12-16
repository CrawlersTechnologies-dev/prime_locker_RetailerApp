/// Formatting and validation helpers. No packages — fixed formats so output
/// doesn't depend on the phone's locale.
library;

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// Keeps a numeric string (phone, IMEI, amount) rendering left-to-right even inside
/// an RTL (Urdu) layout. Wraps it in Unicode isolate marks (LRI … PDI) so the digits,
/// "+" and grouping don't get mirrored. Safe to use in any language.
String ltr(String s) => '⁦$s⁩';

/// True when a string is phone/IMEI/amount/date-like (digits plus + - . , / : ₹ % ( ) spaces),
/// so callers can render it left-to-right in RTL (Urdu) layouts. Plain words return false.
bool isNumericText(String s) {
  final t = s.trim();
  if (t.isEmpty) return false;
  return RegExp(r'^[0-9+\-.,/:()₹%xX\s–—]+$').hasMatch(t) && RegExp(r'[0-9]').hasMatch(t);
}

/// 1225 → "₹1,225", 145000 → "₹1,45,000" (Indian grouping).
String inr(num value) {
  final negative = value < 0;
  var digits = value.abs().round().toString();
  if (digits.length > 3) {
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    digits = '${groups.join(',')},$last3';
  }
  return '${negative ? '−' : ''}₹$digits';
}

/// 320000 → "₹3.2L", 14860 → "₹14,860".
String inrShort(num value) {
  if (value >= 100000) {
    final text = (value / 100000).toStringAsFixed(1);
    return '₹${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}L';
  }
  return inr(value);
}

/// Indian-grouped number without the rupee sign.
String num0(num value) => inr(value).replaceFirst('₹', '');

/// "12 Sep"
String dayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// "12 Sep 2026"
String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// "12 April 2026"
String longDate(DateTime d) => '${d.day} ${_monthsLong[d.month - 1]} ${d.year}';

/// "September"
String monthName(DateTime d) => _monthsLong[d.month - 1];

/// "21:50"
String clock(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// "27 Sep, 21:50"
String dayTime(DateTime d) => '${dayMonth(d)}, ${clock(d)}';

/// "today, 11:02" / "yesterday" / "27 Sep"
String relativeDay(DateTime d, DateTime now) {
  final diff = daysBetween(d, now);
  if (diff == 0) return 'today, ${clock(d)}';
  if (diff == 1) return 'yesterday';
  return dayMonth(d);
}

/// Whole calendar days from [a] to [b].
int daysBetween(DateTime a, DateTime b) =>
    DateTime(b.year, b.month, b.day).difference(DateTime(a.year, a.month, a.day)).inDays;

/// "12th"
String ordinal(int n) {
  if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
  switch (n % 10) {
    case 1:
      return '${n}st';
    case 2:
      return '${n}nd';
    case 3:
      return '${n}rd';
    default:
      return '${n}th';
  }
}

/// "…448210"
String lastDigits(String value, [int count = 6]) =>
    value.length > count ? '…${value.substring(value.length - count)}' : value;

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
  return letters;
}

String greeting(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// Digits only.
String digitsOf(String value) => value.replaceAll(RegExp(r'\D'), '');

/// Rupee amount typed by a user: "₹17,999" → 17999. Returns null if empty or not a number.
int? parseAmount(String value) {
  final d = digitsOf(value);
  return d.isEmpty ? null : int.tryParse(d);
}

/// 10-digit Indian mobile, with or without +91.
bool isIndianMobile(String value) {
  var d = digitsOf(value);
  if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
  return RegExp(r'^[6-9]\d{9}$').hasMatch(d);
}

/// "9845012345" → "+91 98450 12345"
String formatMobile(String value) {
  var d = digitsOf(value);
  if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
  if (d.length != 10) return value;
  return '+91 ${d.substring(0, 5)} ${d.substring(5)}';
}

/// IMEI check digit (Luhn). Catches most typos.
bool isValidImei(String value) {
  final d = digitsOf(value);
  if (d.length != 15) return false;
  var sum = 0;
  for (var i = 0; i < 15; i++) {
    var n = int.parse(d[14 - i]);
    if (i.isOdd) {
      n *= 2;
      if (n > 9) n -= 9;
    }
    sum += n;
  }
  return sum % 10 == 0;
}
