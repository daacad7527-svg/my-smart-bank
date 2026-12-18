class Customer {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String accountNumber;
  final double balance;
  final String accountType;

  Customer({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    required this.accountNumber,
    required this.balance,
    required this.accountType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'accountNumber': accountNumber,
      'balance': balance,
      'accountType': accountType,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      balance: (map['balance'] ?? 0).toDouble(),
      accountType: map['accountType'] ?? 'Savings',
    );
  }
}