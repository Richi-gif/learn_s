class MoneyTransaction {
  final String id;
  final int amount;
  final String description;
  final String type; // "in" atau "out"

  MoneyTransaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.type,
  });

  // Factory untuk membuat objek dari Map (data JSON)
  factory MoneyTransaction.fromJson(Map<String, dynamic> json) =>
      MoneyTransaction(
        id: json['id'],
        amount: json['amount'],
        description: json['description'],
        type: json['type'],
      );

  // Fungsi untuk mengubah objek menjadi Map (untuk disimpan sebagai JSON)
  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'description': description,
        'type': type,
      };
}
