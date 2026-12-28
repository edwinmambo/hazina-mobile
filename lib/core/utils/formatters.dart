import 'dart:math';

final Random _secureRandom = Random.secure();

/// Generates an RFC-4122 version 4 UUID for offline idempotency keys.
String generateUuidV4() {
  final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
  final b = bytes.map(hex).toList();

  return '${b[0]}${b[1]}${b[2]}${b[3]}-'
      '${b[4]}${b[5]}-'
      '${b[6]}${b[7]}-'
      '${b[8]}${b[9]}-'
      '${b[10]}${b[11]}${b[12]}${b[13]}${b[14]}${b[15]}';
}

/// Formats a numeric string (e.g. "125400.50") as Kenyan Shillings with optional privacy blur.
String formatKes(String rawAmount, {String currency = 'KES', bool blurred = false}) {
  if (blurred) {
    return '$currency •••,•••.••';
  }

  final parsed = double.tryParse(rawAmount.trim()) ?? 0;
  final negative = parsed < 0;
  final fixed = parsed.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0];
  final cents = parts.length > 1 ? parts[1] : '00';

  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    final reverseIdx = whole.length - i;
    buffer.write(whole[i]);
    if (reverseIdx > 1 && reverseIdx % 3 == 1) {
      buffer.write(',');
    }
  }

  return '$currency ${negative ? '-' : ''}$buffer.$cents';
}

String currentPeriodMonth([DateTime? date]) {
  final d = (date ?? DateTime.now()).toUtc();
  final m = d.month.toString().padLeft(2, '0');
  return '${d.year}-$m';
}
