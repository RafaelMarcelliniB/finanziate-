class Transaction {
  final String description;
  final double amount;
  final bool isExpense; // true = gasto, false = ingreso
  final DateTime date;
  final String category;

  Transaction({
    required this.description,
    required this.amount,
    required this.isExpense,
    required this.date,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
    'description': description,
    'amount': amount,
    'isExpense': isExpense,
    'date': date.toIso8601String(),
    'category': category,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    description: json['description'],
    amount: json['amount'],
    isExpense: json['isExpense'],
    date: DateTime.parse(json['date']),
    category: json['category'],
  );
}