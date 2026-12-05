import 'transaction_model.dart';

/// Everything persisted for a single user.
class FinanceData {
  const FinanceData({this.monthlyBudget = 0, this.transactions = const []});

  final double monthlyBudget;
  final List<TransactionModel> transactions;

  Map<String, dynamic> toJson() => {
        'budget': monthlyBudget,
        'txns': transactions.map((t) => t.toJson()).toList(),
      };

  factory FinanceData.fromJson(Map<String, dynamic> json) => FinanceData(
        monthlyBudget: (json['budget'] as num?)?.toDouble() ?? 0,
        transactions: (json['txns'] as List? ?? [])
            .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
