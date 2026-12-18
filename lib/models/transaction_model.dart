class BankTransaction {
  final String id;
  final String customerId;
  final String type;
  final double amount;
  final String description;
  final DateTime date;
  final String status;

  BankTransaction({
    required this.id,
    required this.customerId,
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'type': type,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
      'status': status,
    };
  }

  factory BankTransaction.fromMap(
      Map<String, dynamic> map) {
    return BankTransaction(
      id: map['id'] ?? '',
      customerId: map['customerId'] ?? '',
      type: map['type'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ??
          DateTime.now(),
      status: map['status'] ?? 'Pending',
    );
  }
}