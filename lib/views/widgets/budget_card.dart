import 'package:flutter/material.dart';

import '../../core/formatters.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard({
    super.key,
    required this.hasBudget,
    required this.budget,
    required this.spent,
    required this.used,
    required this.remaining,
    required this.isOver,
    required this.onSetBudget,
  });

  final bool hasBudget;
  final double budget;
  final double spent;
  final double used;
  final double remaining;
  final bool isOver;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: !hasBudget
            ? Row(
                children: [
                  const Expanded(child: Text('No monthly budget set.')),
                  TextButton(onPressed: onSetBudget, child: const Text('Set budget')),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Budget: ${formatMoney(spent)} of ${formatMoney(budget)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: used,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                    color: isOver ? scheme.error : scheme.primary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isOver
                        ? 'Over budget by ${formatMoney(-remaining)}'
                        : '${formatMoney(remaining)} left',
                    style: TextStyle(color: isOver ? scheme.error : null),
                  ),
                ],
              ),
      ),
    );
  }
}
