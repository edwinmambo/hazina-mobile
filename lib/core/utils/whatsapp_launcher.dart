import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches WhatsApp (`wa.me`) using the sender's own WhatsApp app (zero Meta API credentials
/// required) and provides 1-tap Kenyan M-Pesa `*334#` USSD dialing.
class HazinaExternalLauncher {
  new _();

  /// Normalizes a Kenyan phone number (`07...`, `01...`, `+254...`, `254...`) to E.164 digits
  /// suitable for `https://wa.me/<digits>`.
  static String? normalizeKenyaPhoneDigits(String? rawPhone) {
    if (rawPhone == null) return null;
    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    if (digits.startsWith('254') && digits.length >= 12) {
      return digits.substring(0, 12);
    }
    if ((digits.startsWith('07') || digits.startsWith('01')) && digits.length == 10) {
      return '254${digits.substring(1)}';
    }
    if ((digits.startsWith('7') || digits.startsWith('1')) && digits.length == 9) {
      return '254$digits';
    }
    return digits.length >= 10 ? digits : null;
  }

  /// Builds a clean Chama invite message with clickable GitHub Pages smart invite link + fallback code.
  static String buildInviteMessage({
    required String chamaName,
    required String inviteCode,
    String? recipientName,
  }) {
    final greeting = (recipientName != null && recipientName.trim().isNotEmpty)
        ? 'Hi ${recipientName.trim().split(' ').first}, '
        : 'Hi! ';
    return '${greeting}you have been invited to join *$chamaName* on Hazina.\n\n'
        'Tap to join on Web or download the Android App:\n'
        'https://edwinmambo.github.io/hazina-web/join/$inviteCode\n\n'
        'Already have the app? hazina://join/$inviteCode\n'
        'Invite Code: *$inviteCode*';
  }

  /// Copies [message] to clipboard as backup and opens WhatsApp directly via `wa.me`.
  /// Returns `true` if WhatsApp launched, `false` if only clipboard copy succeeded.
  static Future<bool> openWhatsApp({required String message, String? kenyanPhone}) async {
    await Clipboard.setData(ClipboardData(text: message));
    final normalized = normalizeKenyaPhoneDigits(kenyanPhone);
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse(
      normalized != null
          ? 'https://wa.me/$normalized?text=$encoded'
          : 'https://wa.me/?text=$encoded',
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }

  /// Opens the phone dialer pre-filled with Safaricom's `*334#` M-Pesa USSD menu.
  static Future<bool> dialMpesaMenu() async {
    final uri = Uri.parse('tel:*334%23');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
