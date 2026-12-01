/// Status manual da cobrança Pix (Regra fundamental: nunca é marcado pago automaticamente).
enum TransactionStatus {
  pending('pending', 'Pendente'),
  paid('paid', 'Pago'),
  cancelled('cancelled', 'Cancelado');

  const TransactionStatus(this.code, this.label);

  final String code;
  final String label;

  static TransactionStatus fromCode(String? code) {
    for (final TransactionStatus status in TransactionStatus.values) {
      if (status.code == code) return status;
    }
    return TransactionStatus.pending;
  }
}
