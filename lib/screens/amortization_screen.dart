import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import '../services/ad_service.dart';
import '../utils/emi_calculator.dart';

class AmortizationScreen extends StatefulWidget {
  final double principal;
  final double annualRate;
  final int tenureMonths;

  const AmortizationScreen({
    super.key,
    required this.principal,
    required this.annualRate,
    required this.tenureMonths,
  });

  @override
  State<AmortizationScreen> createState() => _AmortizationScreenState();
}

class _AmortizationScreenState extends State<AmortizationScreen> {
  InterstitialAd? _interstitialAd;
  late final List<AmortizationEntry> _schedule;
  final _fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _schedule = EmiCalculator.generateSchedule(
      widget.principal,
      widget.annualRate,
      widget.tenureMonths,
    );
    _loadAndShowInterstitial();
  }

  Future<void> _loadAndShowInterstitial() async {
    _interstitialAd = await AdService.loadInterstitialAd();
    _interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => ad.dispose(),
      onAdFailedToShowFullScreenContent: (ad, _) => ad.dispose(),
    );
    _interstitialAd?.show();
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Amortization Schedule'),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView.builder(
              itemCount: _schedule.length,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemBuilder: (context, index) => _ScheduleRow(
                entry: _schedule[index],
                fmt: _fmt,
                isEven: index.isEven,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: const Color(0xFF1A237E),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: const Row(
        children: [
          Expanded(
            flex: 1,
            child: Text('Mo.', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 3,
            child: Text('Principal', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 3,
            child: Text('Interest', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 3,
            child: Text('Balance', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  final AmortizationEntry entry;
  final NumberFormat fmt;
  final bool isEven;

  const _ScheduleRow({
    required this.entry,
    required this.fmt,
    required this.isEven,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: isEven
            ? (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.grey.shade50)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Text(
              '${entry.month}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              fmt.format(entry.principalPaid),
              style: const TextStyle(fontSize: 12, color: Color(0xFF1A237E)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              fmt.format(entry.interestPaid),
              style: const TextStyle(fontSize: 12, color: Color(0xFFE65100)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              fmt.format(entry.balance),
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
