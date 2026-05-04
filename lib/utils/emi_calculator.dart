class EmiCalculator {
  static double calculateEmi(double principal, double annualRate, int tenureMonths) {
    if (principal <= 0 || annualRate <= 0 || tenureMonths <= 0) return 0;
    final double r = annualRate / 12 / 100;
    final double emi = (principal * r * _pow(1 + r, tenureMonths)) /
        (_pow(1 + r, tenureMonths) - 1);
    return emi;
  }

  static double calculateTotalPayment(double emi, int tenureMonths) =>
      emi * tenureMonths;

  static double calculateTotalInterest(double principal, double emi, int tenureMonths) =>
      (emi * tenureMonths) - principal;

  static List<AmortizationEntry> generateSchedule(
      double principal, double annualRate, int tenureMonths) {
    final List<AmortizationEntry> schedule = [];
    if (principal <= 0 || annualRate <= 0 || tenureMonths <= 0) return schedule;

    final double r = annualRate / 12 / 100;
    final double emi = calculateEmi(principal, annualRate, tenureMonths);
    double balance = principal;

    for (int month = 1; month <= tenureMonths; month++) {
      final double interestPaid = balance * r;
      final double principalPaid = emi - interestPaid;
      balance -= principalPaid;
      schedule.add(AmortizationEntry(
        month: month,
        principalPaid: principalPaid,
        interestPaid: interestPaid,
        balance: balance < 0 ? 0 : balance,
      ));
    }
    return schedule;
  }

  static double _pow(double base, int exp) {
    double result = 1;
    for (int i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}

class AmortizationEntry {
  final int month;
  final double principalPaid;
  final double interestPaid;
  final double balance;

  const AmortizationEntry({
    required this.month,
    required this.principalPaid,
    required this.interestPaid,
    required this.balance,
  });
}
