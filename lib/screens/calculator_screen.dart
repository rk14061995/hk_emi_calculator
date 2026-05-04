import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/emi_calculator.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/result_card.dart';
import '../widgets/pie_chart_widget.dart';
import 'amortization_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _principalCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  final _tenureCtrl = TextEditingController();

  double _principal = 500000;
  double _rate = 10.0;
  double _tenureValue = 12;
  bool _tenureInYears = false;
  bool _isDarkMode = false;

  double _emi = 0;
  double _totalInterest = 0;
  double _totalPayment = 0;
  bool _hasResult = false;

  @override
  void initState() {
    super.initState();
    _principalCtrl.text = '500000';
    _rateCtrl.text = '10';
    _tenureCtrl.text = '12';
    _calculate();
  }

  int get _tenureMonths =>
      _tenureInYears ? (_tenureValue * 12).round() : _tenureValue.round();

  void _calculate() {
    final p = double.tryParse(_principalCtrl.text.replaceAll(',', '')) ?? 0;
    final r = double.tryParse(_rateCtrl.text) ?? 0;
    final tv = double.tryParse(_tenureCtrl.text) ?? 0;

    if (p <= 0 || r <= 0 || tv <= 0) return;

    setState(() {
      _principal = p;
      _rate = r;
      _tenureValue = tv;
      final months = _tenureInYears ? (tv * 12).round() : tv.round();
      _emi = EmiCalculator.calculateEmi(p, r, months);
      _totalInterest = EmiCalculator.calculateTotalInterest(p, _emi, months);
      _totalPayment = EmiCalculator.calculateTotalPayment(_emi, months);
      _hasResult = true;
    });
  }

  void _reset() {
    setState(() {
      _principalCtrl.text = '';
      _rateCtrl.text = '';
      _tenureCtrl.text = '';
      _principal = 500000;
      _rate = 10;
      _tenureValue = 12;
      _emi = 0;
      _totalInterest = 0;
      _totalPayment = 0;
      _hasResult = false;
    });
  }

  void _viewAmortization() {
    if (!_hasResult) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AmortizationScreen(
          principal: _principal,
          annualRate: _rate,
          tenureMonths: _tenureMonths,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _principalCtrl.dispose();
    _rateCtrl.dispose();
    _tenureCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode
          ? ThemeData.dark(useMaterial3: true).copyWith(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF3949AB),
                brightness: Brightness.dark,
              ),
            )
          : ThemeData.light(useMaterial3: true).copyWith(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1A237E),
              ),
            ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('EMI Calculator'),
            backgroundColor: const Color(0xFF1A237E),
            foregroundColor: Colors.white,
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
                color: Colors.white,
                onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
                tooltip: 'Toggle theme',
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildInputSection(),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  FocusScope.of(context).unfocus();
                                  if (_formKey.currentState!.validate()) {
                                    _calculate();
                                  }
                                },
                                icon: const Icon(Icons.calculate),
                                label: const Text('Calculate'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A237E),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: _reset,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reset'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF1A237E)),
                                foregroundColor: const Color(0xFF1A237E),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14, horizontal: 16),
                              ),
                            ),
                          ],
                        ),
                        if (_hasResult) ...[
                          const SizedBox(height: 20),
                          ResultCard(
                            emi: _emi,
                            totalInterest: _totalInterest,
                            totalPayment: _totalPayment,
                            principal: _principal,
                          ),
                          const SizedBox(height: 16),
                          PieChartWidget(
                            principal: _principal,
                            totalInterest: _totalInterest,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _viewAmortization,
                            icon: const Icon(Icons.table_chart),
                            label: const Text('View Amortization Schedule'),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF1A237E)),
                              foregroundColor: const Color(0xFF1A237E),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
              const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InputField(
              label: 'Loan Amount (₹)',
              controller: _principalCtrl,
              hint: 'e.g. 500000',
              keyboardType: TextInputType.number,
              icon: Icons.currency_rupee,
              sliderMin: 10000,
              sliderMax: 10000000,
              sliderValue: _principal.clamp(10000, 10000000),
              onSliderChanged: (v) {
                setState(() {
                  _principal = v;
                  _principalCtrl.text = v.round().toString();
                });
                _calculate();
              },
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter loan amount';
                final val = double.tryParse(v.replaceAll(',', ''));
                if (val == null || val <= 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 16),
            _InputField(
              label: 'Interest Rate (% per annum)',
              controller: _rateCtrl,
              hint: 'e.g. 10.5',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              icon: Icons.percent,
              sliderMin: 1,
              sliderMax: 30,
              sliderValue: _rate.clamp(1, 30),
              onSliderChanged: (v) {
                setState(() {
                  _rate = double.parse(v.toStringAsFixed(1));
                  _rateCtrl.text = _rate.toString();
                });
                _calculate();
              },
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter interest rate';
                final val = double.tryParse(v);
                if (val == null || val <= 0 || val > 100) return 'Enter a valid rate (1–100)';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _InputField(
                    label: _tenureInYears ? 'Tenure (Years)' : 'Tenure (Months)',
                    controller: _tenureCtrl,
                    hint: _tenureInYears ? 'e.g. 5' : 'e.g. 60',
                    keyboardType: TextInputType.number,
                    icon: Icons.calendar_today,
                    sliderMin: 1,
                    sliderMax: _tenureInYears ? 30 : 360,
                    sliderValue: _tenureValue.clamp(1, _tenureInYears ? 30 : 360),
                    onSliderChanged: (v) {
                      setState(() {
                        _tenureValue = v.roundToDouble();
                        _tenureCtrl.text = _tenureValue.round().toString();
                      });
                      _calculate();
                    },
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Enter tenure';
                      final val = double.tryParse(v);
                      if (val == null || val <= 0) return 'Enter a valid tenure';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    const Text('Yrs', style: TextStyle(fontSize: 12)),
                    Switch(
                      value: _tenureInYears,
                      onChanged: (v) {
                        setState(() {
                          _tenureInYears = v;
                          _tenureValue = v ? 5 : 60;
                          _tenureCtrl.text = _tenureValue.round().toString();
                        });
                        _calculate();
                      },
                      activeColor: const Color(0xFF1A237E),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final IconData icon;
  final double sliderMin;
  final double sliderMax;
  final double sliderValue;
  final ValueChanged<double> onSliderChanged;
  final String? Function(String?) validator;

  const _InputField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.keyboardType,
    required this.icon,
    required this.sliderMin,
    required this.sliderMax,
    required this.sliderValue,
    required this.onSliderChanged,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20, color: const Color(0xFF1A237E)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
            ),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          validator: validator,
        ),
        Slider(
          value: sliderValue,
          min: sliderMin,
          max: sliderMax,
          activeColor: const Color(0xFF1A237E),
          inactiveColor: const Color(0xFFBBCCEE),
          onChanged: onSliderChanged,
        ),
      ],
    );
  }
}
