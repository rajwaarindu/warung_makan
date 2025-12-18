class PaymentHistory {
  final String uuid;
  final String username;
  final String email;
  final String foodOrdered;
  final double cost;
  final String paymentMethod;
  final DateTime paidWhen;
  final String? address;
  final String? userId;
  final String status;

  PaymentHistory({
    required this.uuid,
    required this.username,
    required this.email,
    required this.foodOrdered,
    required this.cost,
    required this.paymentMethod,
    required this.paidWhen,
    required this.status,
    this.address,
    this.userId,
  });

  factory PaymentHistory.fromMap(Map<String, dynamic> json) {
    final paidRaw = json['paid_when'];
    final costRaw = json['cost'];

    return PaymentHistory(
      uuid: (json['uuid'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      foodOrdered: (json['food_ordered'] ?? '').toString(),
      cost: costRaw is num ? costRaw.toDouble() : double.tryParse(costRaw.toString()) ?? 0.0,
      paymentMethod: (json['payment_method'] ?? '').toString(),
      paidWhen: paidRaw is String ? DateTime.parse(paidRaw) : (paidRaw as DateTime),
      address: (json['Address'] ?? json['address'])?.toString(),
      userId: json['user_id']?.toString(),
      status: (json['status'] ?? '').toString(),
    );
  }
}
