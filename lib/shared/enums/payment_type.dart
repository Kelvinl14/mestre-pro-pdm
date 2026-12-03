enum PaymentType {
  daily('Diária'),
  weekly('Semanal'),
  fortnightly('Quinzenal'),
  monthly('Mensal'),
  task('Tarefa');

  const PaymentType(this.label);
  final String label;

  static PaymentType fromString(String label) {
    return PaymentType.values.firstWhere(
      (t) =>
          t.label.toLowerCase() == label.toLowerCase() ||
          t.name.toLowerCase() == label.toLowerCase(),
      orElse: () => PaymentType.daily,
    );
  }
}
