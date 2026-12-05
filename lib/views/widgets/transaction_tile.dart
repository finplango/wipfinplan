import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../models/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, required this.onDelete});

  final TransactionModel transaction;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = transaction;
    final color = t.isIncome ? Colors.green.shade800 : Colors.red.shade800;
    final bg = t.isIncome ? Colors.green.shade100 : Colors.red.shade100;

    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: bg,
          child: Icon(t.isIncome ? Icons.south_west : Icons.north_east, color: color),
        ),
        title: Text(t.title),
        subtitle: Text('${t.category} · ${formatDate(t.date)}'),
        trailing: Text(
          '${t.isIncome ? '+' : '-'}${formatMoney(t.amount)}',
          style: TextStyle(fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}
