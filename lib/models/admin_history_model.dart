class AdminOrder {
  final String uuid;
  final String? userId;
  final String username;
  final String email;
  final String foodOrdered;
  final double cost;
  final String paymentMethod;
  final DateTime paidWhen;
  final String? address;
  final String status;

  AdminOrder({
    required this.uuid,
    required this.userId,
    required this.username,
    required this.email,
    required this.foodOrdered,
    required this.cost,
    required this.paymentMethod,
    required this.paidWhen,
    required this.address,
    required this.status,
  });

  factory AdminOrder.fromRow(Map<String, dynamic> row) {
    final costRaw = row['cost'];
    final cost = costRaw is num ? costRaw.toDouble() : 0.0;

    final paidRaw = row['paid_when'];
    final paidWhen = paidRaw is String
        ? DateTime.parse(paidRaw)
        : (paidRaw is DateTime ? paidRaw : DateTime.now());

    return AdminOrder(
      uuid: row['uuid'].toString(),
      userId: row['user_id']?.toString(),
      username: (row['username'] ?? '').toString(),
      email: (row['email'] ?? '').toString(),
      foodOrdered: (row['food_ordered'] ?? '').toString(),
      cost: cost,
      paymentMethod: (row['payment_method'] ?? '').toString(),
      paidWhen: paidWhen,
      address: row['Address']?.toString(),
      status: (row['status'] ?? 'pesanan diterima').toString(),
    );
  }

  AdminOrder copyWith({
    String? status,
  }) {
    return AdminOrder(
      uuid: uuid,
      userId: userId,
      username: username,
      email: email,
      foodOrdered: foodOrdered,
      cost: cost,
      paymentMethod: paymentMethod,
      paidWhen: paidWhen,
      address: address,
      status: status ?? this.status,
    );
  }
}
