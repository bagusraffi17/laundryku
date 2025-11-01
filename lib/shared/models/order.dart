/// Order model untuk database
class Order {
  final int? id;
  final int customerId;
  final double weight;
  final String serviceType;
  final double price;
  final String status;
  final String? photoUrl;
  final DateTime date;

  Order({
    this.id,
    required this.customerId,
    required this.weight,
    required this.serviceType,
    required this.price,
    required this.status,
    this.photoUrl,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      'weight': weight,
      'service_type': serviceType,
      'price': price,
      'status': status,
      'photo_url': photoUrl,
      'date': date.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as int?,
      customerId: map['customer_id'] as int,
      weight: map['weight'] as double,
      serviceType: map['service_type'] as String,
      price: map['price'] as double,
      status: map['status'] as String,
      photoUrl: map['photo_url'] as String?,
      date: DateTime.parse(map['date'] as String),
    );
  }

  Order copyWith({
    int? id,
    int? customerId,
    double? weight,
    String? serviceType,
    double? price,
    String? status,
    String? photoUrl,
    DateTime? date,
  }) {
    return Order(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      weight: weight ?? this.weight,
      serviceType: serviceType ?? this.serviceType,
      price: price ?? this.price,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      date: date ?? this.date,
    );
  }
}

