import 'package:flutter/material.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/finance_controller.dart';
import '../../core/constants.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/budget_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.auth, required this.finance});

  final AuthController auth;
  final FinanceController finance;

  Future<void> _editBudget(BuildContext context) async {
    final controller = TextEditingController(
      text: finance.hasBudget ? finance.monthlyBudget.toStringAsFixed(0) : '',
    );
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Monthly spending budget'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(prefixText: '$currencySymbol '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(controller.text) ?? 0),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) await finance.setBudget(value);
  }

  Future<void> _addTransaction(BuildContext context) async {
    final input = await showModalBottomSheet<NewTransactionInput>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddTransactionSheet(),
    );
    if (input != null) {
      await finance.addTransaction(
        title: input.title,
        amount: input.amount,
        isIncome: input.isIncome,
        category: input.category,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: finance,
      builder: (context, _) {
        final items = finance.transactions;
        return Scaffold(
          appBar: AppBar(
            title: Text('Hi, ${auth.currentUser}'),
            actions: [
              IconButton(
                tooltip: 'Set budget',
                icon: const Icon(Icons.flag_outlined),
                onPressed: () => _editBudget(context),
              ),
              IconButton(
                tooltip: 'Log out',
                icon: const Icon(Icons.logout),
                onPressed: auth.logout,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addTransaction(context),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              SummaryCard(
                balance: finance.balance,
                income: finance.income,
                expense: finance.expense,
              ),
              const SizedBox(height: 12),
              BudgetCard(
                hasBudget: finance.hasBudget,
                budget: finance.monthlyBudget,
                spent: finance.expense,
                used: finance.budgetUsed,
                remaining: finance.budgetRemaining,
                isOver: finance.isOverBudget,
                onSetBudget: () => _editBudget(context),
              ),
              const SizedBox(height: 16),
              Text('Transactions', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('Nothing yet. Tap Add to log your first one.')),
                ),
              for (final t in items)
                TransactionTile(
                  transaction: t,
                  onDelete: () => finance.removeTransaction(t.id),
                ),
            ],
          ),
        );
      },
    );
  }
}
