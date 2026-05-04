import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PieChartWidget extends StatefulWidget {
  final double principal;
  final double totalInterest;

  const PieChartWidget({
    super.key,
    required this.principal,
    required this.totalInterest,
  });

  @override
  State<PieChartWidget> createState() => _PieChartWidgetState();
}

class _PieChartWidgetState extends State<PieChartWidget> {
  int _touchedIndex = -1;

  String _format(double value) =>
      NumberFormat.compact(locale: 'en_IN').format(value);

  @override
  Widget build(BuildContext context) {
    final total = widget.principal + widget.totalInterest;
    if (total <= 0) return const SizedBox.shrink();

    final principalPercent = (widget.principal / total * 100).toStringAsFixed(1);
    final interestPercent = (widget.totalInterest / total * 100).toStringAsFixed(1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Principal vs Interest',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      setState(() {
                        if (response == null || response.touchedSection == null) {
                          _touchedIndex = -1;
                        } else {
                          _touchedIndex =
                              response.touchedSection!.touchedSectionIndex;
                        }
                      });
                    },
                  ),
                  sections: [
                    PieChartSectionData(
                      value: widget.principal,
                      color: const Color(0xFF1A237E),
                      title: '₹${_format(widget.principal)}\n$principalPercent%',
                      radius: _touchedIndex == 0 ? 75 : 65,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    PieChartSectionData(
                      value: widget.totalInterest,
                      color: const Color(0xFF00BCD4),
                      title: '₹${_format(widget.totalInterest)}\n$interestPercent%',
                      radius: _touchedIndex == 1 ? 75 : 65,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  centerSpaceRadius: 30,
                  sectionsSpace: 3,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: const Color(0xFF1A237E), label: 'Principal'),
                const SizedBox(width: 24),
                _LegendDot(color: const Color(0xFF00BCD4), label: 'Interest'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
