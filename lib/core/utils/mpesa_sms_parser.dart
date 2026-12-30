/// Privacy-safe Kenyan M-Pesa confirmation SMS parser.
///
/// Extracts ONLY the transaction reference, KES amount, and counterparty name/phone
/// relevant to a Chama contribution. It explicitly strips and discards any
/// "New M-Pesa balance is ..." clause so personal wallet balances of members or
/// Treasurers are never parsed, displayed, logged, or stored.
class ParsedMpesaSms {
  const new({
    required this.receiptCode,
    required this.amount,
    this.counterpartyName,
    this.counterpartyPhone,
    this.hadPersonalBalanceStripped = false,
  });

  final String receiptCode;
  final String amount;
  final String? counterpartyName;
  final String? counterpartyPhone;
  final bool hadPersonalBalanceStripped;
}

class MpesaSmsParser {
  new _();

  static final RegExp _balanceClauseRegex = RegExp(
    r'new\s+m-?pesa\s+balance\s+is\s+[^.]+\.?',
    caseSensitive: false,
  );

  static final RegExp _receiptRegex = RegExp(r'\b([A-Z0-9]{10})\b');

  static final RegExp _amountRegex = RegExp(
    r'(?:ksh|kes)\.?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp _counterpartyRegex = RegExp(
    r'(?:sent\s+to|paid\s+to|received\s+from)\s+([A-Za-z][A-Za-z\s.\-]{1,48}?)(?:\s+(0[17]\d{8}|254[17]\d{8}))?(?:\s+on\b|\s+for\b|\.|,|$)',
    caseSensitive: false,
  );

  /// Removes any personal M-Pesa balance text from raw SMS content.
  static String stripPersonalBalance(String rawSms) {
    return rawSms.replaceAll(_balanceClauseRegex, '[balance hidden]').trim();
  }

  /// Parses an M-Pesa SMS and returns null if neither a receipt code nor KES amount is found.
  static ParsedMpesaSms? parse(String rawSms) {
    final trimmed = rawSms.trim();
    if (trimmed.isEmpty) return null;

    final hadBalance = _balanceClauseRegex.hasMatch(trimmed);
    // Strip balance BEFORE running amount regex so the balance figure can NEVER be matched!
    final sanitized = trimmed.replaceAll(_balanceClauseRegex, '');

    final receiptMatch = _receiptRegex.firstMatch(sanitized.toUpperCase());
    final amountMatch = _amountRegex.firstMatch(sanitized);

    if (receiptMatch == null && amountMatch == null) {
      return null;
    }

    final rawAmount = (amountMatch?.group(1) ?? '0').replaceAll(',', '');
    final parsedAmt = double.tryParse(rawAmount) ?? 0;
    final formattedAmount = parsedAmt > 0 ? parsedAmt.toStringAsFixed(2) : '0.00';

    final partyMatch = _counterpartyRegex.firstMatch(sanitized);
    final partyName = partyMatch?.group(1)?.trim();
    final partyPhone = partyMatch?.group(2)?.trim();

    return ParsedMpesaSms(
      receiptCode: receiptMatch?.group(1) ?? '',
      amount: formattedAmount,
      counterpartyName: (partyName != null && partyName.isNotEmpty) ? partyName : null,
      counterpartyPhone: (partyPhone != null && partyPhone.isNotEmpty) ? partyPhone : null,
      hadPersonalBalanceStripped: hadBalance,
    );
  }
}
