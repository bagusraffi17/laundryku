/// Payment model untuk database
class Payment {
  final int? id;
  final int orderId;
  final double amount;
  final String paymentMethod;
  final DateTime paidDate;

  Payment({
    this.id,
    required this.orderId,
    required this.amount,
    required this.paymentMethod,
    required this.paidDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'amount': amount,
      'payment_method': paymentMethod,
      'paid_date': paidDate.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      amount: map['amount'] as double,
      paymentMethod: map['payment_method'] as String,
      paidDate: DateTime.parse(map['paid_date'] as String),
    );
  }

  Payment copyWith({
    int? id,
    int? orderId,
    double? amount,
    String? paymentMethod,
    DateTime? paidDate,
  }) {
    return Payment(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paidDate: paidDate ?? this.paidDate,
    );
  }
}

