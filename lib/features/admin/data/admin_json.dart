/// Small helpers shared by the admin models: tolerant JSON reading and date formatting.
///
/// The server sends datetimes in UTC with a trailing `Z`; [parseDateTime] keeps them as
/// UTC values and the format functions convert to the device's local time for display.
library;

Map<String, dynamic> asMap(Object? value) =>
    value is Map<String, dynamic> ? value : <String, dynamic>{};

List<dynamic> asList(Object? value) => value is List ? value : const <dynamic>[];

int asInt(Object? value, [int fallback = 0]) => value is num ? value.toInt() : fallback;

int? asIntOrNull(Object? value) => value is num ? value.toInt() : null;

String asString(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

String? asStringOrNull(Object? value) => value is String ? value : null;

bool asBool(Object? value, [bool fallback = false]) =>
    value is bool ? value : fallback;

List<int> asIntList(Object? value) => [
  for (final item in asList(value))
    if (item is num) item.toInt(),
];

DateTime? parseDateTime(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }
  return DateTime.tryParse(value);
}

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _two(int value) => value.toString().padLeft(2, '0');

/// `14 Nov 2026, 18:30` in the device's local time; `-` when there is no value.
String formatDateTime(DateTime? value) {
  if (value == null) {
    return '-';
  }
  final local = value.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}, '
      '${_two(local.hour)}:${_two(local.minute)}';
}

/// `14 Nov 2026` for a calendar date (no time zone shift); `-` when there is no value.
String formatDate(DateTime? value) {
  if (value == null) {
    return '-';
  }
  return '${value.day} ${_months[value.month - 1]} ${value.year}';
}

/// `08:00` from the server's `08:00:00`; unknown text is returned unchanged.
String formatClock(String? value) {
  if (value == null || value.isEmpty) {
    return '-';
  }
  final parts = value.split(':');
  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : value;
}

/// `carried_forward` -> `Carried forward`.
String humanize(String value) {
  if (value.isEmpty) {
    return value;
  }
  final spaced = value.replaceAll('_', ' ');
  return spaced[0].toUpperCase() + spaced.substring(1);
}

/// `2026-11-14` for query parameters.
String isoDate(DateTime value) =>
    '${value.year}-${_two(value.month)}-${_two(value.day)}';
