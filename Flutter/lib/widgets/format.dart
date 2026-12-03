/// 12417 -> "12.4K", 980 -> "980".
String compactCount(int n) {
  if (n < 1000) return '$n';
  final v = n / 1000;
  var s = v >= 100 ? v.round().toString() : v.toStringAsFixed(1);
  if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
  return '${s}K';
}

/// 12417 -> "12,417".
String groupedCount(int n) {
  final digits = n.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Joins non-empty parts, skipping duplicates ignoring case.
String joinDistinct(Iterable<String> parts, {String separator = '  •  '}) {
  final seen = <String>{};
  final out = <String>[];
  for (final p in parts) {
    final t = p.trim();
    if (t.isEmpty) continue;
    if (seen.add(t.toLowerCase())) out.add(t);
  }
  return out.join(separator);
}

/// "just now", "5 min ago", "3 days ago", "2 months ago".
String timeAgo(DateTime? time) {
  if (time == null) return '';
  final diff = DateTime.now().difference(time.toLocal());
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} hr ago';
  if (diff.inDays < 7) return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
  if (diff.inDays < 30) {
    final w = diff.inDays ~/ 7;
    return '$w week${w == 1 ? '' : 's'} ago';
  }
  if (diff.inDays < 365) {
    final m = diff.inDays ~/ 30;
    return '$m month${m == 1 ? '' : 's'} ago';
  }
  final y = diff.inDays ~/ 365;
  return '$y year${y == 1 ? '' : 's'} ago';
}
