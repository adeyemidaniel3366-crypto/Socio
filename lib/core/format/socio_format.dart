/// Small, dependency-free formatting helpers.
library;

/// `1284` becomes `1.3k`, `1200000` becomes `1.2m`.
String compactCount(int value) {
  if (value < 1000) {
    return '$value';
  }
  if (value < 1000000) {
    final double thousands = value / 1000;
    return '${_trim(thousands)}k';
  }
  final double millions = value / 1000000;
  return '${_trim(millions)}m';
}

String _trim(double value) {
  final String fixed = value.toStringAsFixed(1);
  return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
}

/// `just now`, `4 min ago`, `3h ago`, `Yesterday`.
String relativeTime(DateTime time, DateTime now) {
  final Duration difference = now.difference(time);
  if (difference.inSeconds < 45) {
    return 'just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours}h ago';
  }
  if (difference.inDays == 1) {
    return 'Yesterday';
  }
  if (difference.inDays < 7) {
    return '${difference.inDays} days ago';
  }
  return '${time.day}/${time.month}';
}

/// `00:42` style clock for calls and countdowns.
String clockLabel(Duration duration) {
  final Duration safe = duration.isNegative ? Duration.zero : duration;
  final String minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
  final String seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (safe.inHours > 0) {
    final String hours = safe.inHours.toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

/// `19:30`, using 24-hour time to stay locale-neutral in the prototype.
String shortTimeOfDay(DateTime time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// `18 people`, `1 person`.
String personCount(int value) =>
    value == 1 ? '1 person' : '$value people';
