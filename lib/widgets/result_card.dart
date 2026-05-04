import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class ResultCard extends StatelessWidget {
  final double emi;
  final double totalInterest;
  final double totalPayment;
  final double principal;

  const ResultCard({
    super.key,
    required this.emi,
    required this.totalInterest,
    required this.totalPayment,
    required this.principal,
  });

  String _format(double value) =>
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)
          .format(value);

  void _share() {
    Share.share(
      'EMI Calculation Result\n'
      'Monthly EMI: ${_format(emi)}\n'
      'Total Interest: ${_format(totalInterest)}\n'
      'Total Payment: ${_format(totalPayment)}\n'
      'Calculated via EMI Calculator App',
    );
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(
      text: 'Monthly EMI: ${_format(emi)}, '
          'Total Interest: ${_format(totalInterest)}, '
          'Total Payment: ${_format(totalPayment)}',
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Result copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1A237E), const Color(0xFF283593)]
                : [const Color(0xFF1A237E), const Color(0xFF3949AB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'EMI Breakdown',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.copy, color: Colors.white70, size: 20),
                      onPressed: () => _copy(context),
                      tooltip: 'Copy',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white70, size: 20),
                      onPressed: _share,
                      tooltip: 'Share',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _format(emi),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.3, end: 0),
            const Text(
              'Monthly EMI',
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white24),
            const SizedBox(height: 12),
            _ResultRow(label: 'Principal Amount', value: _format(principal)),
            const SizedBox(height: 10),
            _ResultRow(
              label: 'Total Interest',
              value: _format(totalInterest),
              valueColor: const Color(0xFFFFCC02),
            ),
            const SizedBox(height: 10),
            _ResultRow(
              label: 'Total Payment',
              value: _format(totalPayment),
              valueColor: const Color(0xFF4DFFA4),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ResultRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
