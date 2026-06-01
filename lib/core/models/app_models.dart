class AppTransaction {
  final String id;
  final double amount;
  final String type; // 'income' | 'expense'
  final String category;
  final String accountId;
  final String currencyCode;
  final DateTime date;
  final String note;
  final bool isRecurring;

  const AppTransaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.accountId,
    required this.currencyCode,
    required this.date,
    this.note = '',
    this.isRecurring = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'type': type,
        'category': category,
        'account_id': accountId,
        'currency_code': currencyCode,
        'date': date.toIso8601String(),
        'note': note,
        'is_recurring': isRecurring ? 1 : 0,
      };

  factory AppTransaction.fromMap(Map<String, dynamic> m) => AppTransaction(
        id: m['id'] as String,
        amount: (m['amount'] as num).toDouble(),
        type: m['type'] as String,
        category: m['category'] as String,
        accountId: m['account_id'] as String,
        currencyCode: m['currency_code'] as String,
        date: DateTime.parse(m['date'] as String),
        note: m['note'] as String? ?? '',
        isRecurring: (m['is_recurring'] as int? ?? 0) == 1,
      );
}

class AppAccount {
  final String id;
  final String name;
  final String type; // 'cash' | 'bank' | 'card' | 'savings'
  double balance;
  final String currencyCode;
  final int colorIndex;

  AppAccount({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.currencyCode,
    this.colorIndex = 0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'balance': balance,
        'currency_code': currencyCode,
        'color_index': colorIndex,
      };

  factory AppAccount.fromMap(Map<String, dynamic> m) => AppAccount(
        id: m['id'] as String,
        name: m['name'] as String,
        type: m['type'] as String,
        balance: (m['balance'] as num).toDouble(),
        currencyCode: m['currency_code'] as String,
        colorIndex: m['color_index'] as int? ?? 0,
      );
}

class Budget {
  final String id;
  final String category;
  final double amount;
  final int month;
  final int year;

  const Budget({
    required this.id,
    required this.category,
    required this.amount,
    required this.month,
    required this.year,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'amount': amount,
        'month': month,
        'year': year,
      };

  factory Budget.fromMap(Map<String, dynamic> m) => Budget(
        id: m['id'] as String,
        category: m['category'] as String,
        amount: (m['amount'] as num).toDouble(),
        month: m['month'] as int,
        year: m['year'] as int,
      );
}

class Debt {
  final String id;
  final String name;
  final String creditor;
  final double totalAmount;
  double paidAmount;
  final double installmentAmount;
  final DateTime dueDate;
  final String currencyCode;
  final String type; // 'owe' | 'owed'

  Debt({
    required this.id,
    required this.name,
    required this.creditor,
    required this.totalAmount,
    required this.paidAmount,
    required this.installmentAmount,
    required this.dueDate,
    required this.currencyCode,
    required this.type,
  });

  double get remaining => totalAmount - paidAmount;
  double get progress => totalAmount > 0 ? paidAmount / totalAmount : 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'creditor': creditor,
        'total_amount': totalAmount,
        'paid_amount': paidAmount,
        'installment_amount': installmentAmount,
        'due_date': dueDate.toIso8601String(),
        'currency_code': currencyCode,
        'type': type,
      };

  factory Debt.fromMap(Map<String, dynamic> m) => Debt(
        id: m['id'] as String,
        name: m['name'] as String,
        creditor: m['creditor'] as String,
        totalAmount: (m['total_amount'] as num).toDouble(),
        paidAmount: (m['paid_amount'] as num).toDouble(),
        installmentAmount: (m['installment_amount'] as num).toDouble(),
        dueDate: DateTime.parse(m['due_date'] as String),
        currencyCode: m['currency_code'] as String,
        type: m['type'] as String,
      );
}
