import 'dart:convert';

import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generates verifiable, print/WhatsApp-shareable PDF reports:
/// 1. Member Personal Passbook PDF (standing + YTD contributions)
/// 2. Treasurer General Meeting / Cycle Progress Report PDF
class HazinaPdfService {
  new _();

  static const _terracotta = PdfColor.fromInt(0xFF171721);
  static const _darkInk = PdfColor.fromInt(0xFF28253B);
  static const _mutedInk = PdfColor.fromInt(0xFF554E7B);
  static const _tintSurface = PdfColor.fromInt(0xFFEDECFB);

  static Future<void> shareMemberPassbookPdf({
    required MobileUserProfile user,
    required MobileMembership membership,
    required MemberSummaryItem? summary,
    required List<ContributionItem> myContributions,
  }) async {
    final doc = pw.Document(
      title: '${membership.groupName} — Member Passbook',
      author: 'Hazina Chama OS',
    );
    final nowDate = DateTime.now().toIso8601String().substring(0, 10);
    final currency = membership.currency;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: _terracotta,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'HAZINA MEMBER PASSBOOK',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      membership.groupName,
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Generated: $nowDate',
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                    ),
                    pw.Text(
                      'Invite Code: ${membership.inviteCode}',
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: _tintSurface,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      user.fullName,
                      style: const pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: _darkInk,
                      ),
                    ),
                    pw.Text(
                      '${user.phone} · ${user.email}',
                      style: const pw.TextStyle(fontSize: 10, color: _mutedInk),
                    ),
                    pw.Text(
                      'Role: ${membership.displayRole}',
                      style: const pw.TextStyle(fontSize: 10, color: _mutedInk),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Total Contributed',
                      style: const pw.TextStyle(fontSize: 9, color: _mutedInk),
                    ),
                    pw.Text(
                      formatKes(summary?.totalEquity ?? '0.00', currency: currency),
                      style: const pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: _terracotta,
                      ),
                    ),
                    pw.Text(
                      'Streak: ${summary?.contributionStreakMonths ?? 0} months',
                      style: const pw.TextStyle(fontSize: 9, color: _mutedInk),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (membership.enableLoans) ...[
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Active Loan Principal: '
                  '${formatKes(summary?.activeLoanPrincipal ?? '0.00', currency: currency)}',
                  style: const pw.TextStyle(fontSize: 10, color: _darkInk),
                ),
                pw.Text(
                  'Unpaid Fines: ${formatKes(summary?.unpaidFines ?? '0.00', currency: currency)}',
                  style: const pw.TextStyle(fontSize: 10, color: _darkInk),
                ),
              ],
            ),
          ],
          pw.SizedBox(height: 18),
          pw.Text(
            'My Contribution History (${myContributions.length} entries)',
            style: const pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _darkInk,
            ),
          ),
          pw.SizedBox(height: 8),
          if (myContributions.isEmpty)
            pw.Text(
              'No contributions recorded yet in this Chama.',
              style: const pw.TextStyle(fontSize: 10, color: _mutedInk),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: const pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: _terracotta),
              cellStyle: const pw.TextStyle(fontSize: 9, color: _darkInk),
              oddRowDecoration: const pw.BoxDecoration(color: _tintSurface),
              headers: const ['Date', 'Period', 'Pot / Category', 'Method', 'Ref', 'Amount'],
              data: [
                for (final c in myContributions)
                  [
                    c.paidAt.toIso8601String().substring(0, 10),
                    c.periodMonth,
                    c.category,
                    c.paymentMethod,
                    c.externalRef ?? '-',
                    formatKes(c.amount, currency: currency),
                  ],
              ],
            ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Verified by Hazina Double-Entry Ledger · Immutable Audit Trail',
            style: const pw.TextStyle(fontSize: 8.5, color: _mutedInk),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'hazina_passbook_${membership.groupName.toLowerCase().replaceAll(' ', '_')}.pdf',
    );
  }

  static Future<void> shareTreasurerCycleReportPdf({
    required MobileMembership membership,
    required GroupOverviewItem? overview,
    required List<RulePotItem> rules,
    required List<MemberItem> members,
  }) async {
    final doc = pw.Document(
      title: '${membership.groupName} — Treasurer General Meeting Report',
      author: 'Hazina Chama OS',
    );
    final nowDate = DateTime.now().toIso8601String().substring(0, 10);
    final currency = membership.currency;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: _terracotta,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TREASURER PROGRESS & GENERAL MEETING REPORT',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      membership.groupName,
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  'As of $nowDate',
                  style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            children: [
              _summaryBox(
                'Liquid Pool Balance',
                formatKes(overview?.poolBalance ?? '0.00', currency: currency),
              ),
              pw.SizedBox(width: 8),
              _summaryBox(
                'Total Member Equity',
                formatKes(overview?.totalSavings ?? '0.00', currency: currency),
              ),
              pw.SizedBox(width: 8),
              _summaryBox(
                'Transfer & M-Pesa Costs',
                formatKes(overview?.operatingExpenses ?? '0.00', currency: currency),
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Active Contribution Pots (${rules.length})',
            style: const pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _darkInk,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: const pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: _terracotta),
            cellStyle: const pw.TextStyle(fontSize: 9, color: _darkInk),
            oddRowDecoration: const pw.BoxDecoration(color: _tintSurface),
            headers: const ['Pot Name', 'Cadence', 'Hands', 'Collected', 'Expected', 'Next Turn'],
            data: [
              for (final r in rules)
                [
                  r.name,
                  r.displayFrequency,
                  '${r.effectiveHands}',
                  formatKes(r.currentPeriodCollected, currency: currency),
                  formatKes(r.expectedPerRound, currency: currency),
                  _nextTurnLabel(r),
                ],
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Member Standing Summary (${members.length} Active Members)',
            style: const pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _darkInk,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: const pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: _terracotta),
            cellStyle: const pw.TextStyle(fontSize: 9, color: _darkInk),
            oddRowDecoration: const pw.BoxDecoration(color: _tintSurface),
            headers: const ['Member Name', 'Phone', 'Role', 'Total Savings', 'Active Loan'],
            data: [
              for (final m in members)
                [
                  m.fullName,
                  m.phone,
                  m.role,
                  formatKes(m.savings, currency: currency),
                  formatKes(m.loanPrincipal, currency: currency),
                ],
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Prepared via Hazina Treasurer Desk · Double-Entry Reconciled',
            style: const pw.TextStyle(fontSize: 8.5, color: _mutedInk),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'hazina_treasurer_report_${membership.groupName.toLowerCase().replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _summaryBox(String label, String value) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: _tintSurface,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label, style: const pw.TextStyle(fontSize: 8.5, color: _mutedInk)),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: const pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: _darkInk,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _nextTurnLabel(RulePotItem r) {
    final slots = (jsonDecode(r.slotsJson) as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();
    final active =
        slots.where((s) => s['status'] == 'COLLECTING').firstOrNull ??
        slots.where((s) => s['status'] == 'UPCOMING').firstOrNull;
    if (active == null) return '-';
    return '${active['recipientName']} (${active['periodLabel']})';
  }
}
