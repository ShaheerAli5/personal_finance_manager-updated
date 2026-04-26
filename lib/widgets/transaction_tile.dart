import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../screens/add_transaction_screen.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile(this.transaction, {super.key});

  final TransactionModel transaction;

  static const _categoryIcons = {
    'Food': Icons.restaurant_rounded,
    'Transport': Icons.directions_car_filled_rounded,
    'Shopping': Icons.shopping_bag_rounded,
    'Bills': Icons.receipt_long_rounded,
    'Entertainment': Icons.movie_creation_rounded,
    'Health': Icons.favorite_rounded,
    'Education': Icons.school_rounded,
    'Salary': Icons.payments_rounded,
    'Business': Icons.business_center_rounded,
    'General': Icons.widgets_rounded,
  };

  static const _categoryColors = {
    'Food': Color(0xFFF59E0B),
    'Transport': Color(0xFF3B82F6),
    'Shopping': Color(0xFFEC4899),
    'Bills': Color(0xFFEF4444),
    'Entertainment': Color(0xFF8B5CF6),
    'Health': Color(0xFF10B981),
    'Education': Color(0xFF6366F1),
    'Salary': Color(0xFF14B8A6),
    'Business': Color(0xFF06B6D4),
    'General': Color(0xFF64748B),
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryColor = _categoryColors[transaction.category] ?? const Color(0xFF64748B);
    final categoryIcon = _categoryIcons[transaction.category] ?? Icons.widgets_rounded;
    final amountColor = transaction.isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) {
        context.read<TransactionProvider>().deleteTransaction(transaction.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction deleted.')),
        );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF97316), Color(0xFFDC2626)],
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 30),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AddTransactionScreen(transaction: transaction),
              ),
            );
          },
          borderRadius: BorderRadius.circular(28),
          child: Ink(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF10212B) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark ? const Color(0xFF23404D) : const Color(0xFFDCE8F2),
              ),
              boxShadow: [
                BoxShadow(
                  color: categoryColor.withAlpha(16),
                  blurRadius: 18,
                  offset: const Offset(0, 12),
                  spreadRadius: -12,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [categoryColor, categoryColor.withAlpha(170)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: categoryColor.withAlpha(50),
                        blurRadius: 14,
                        offset: const Offset(0, 10),
                        spreadRadius: -8,
                      ),
                    ],
                  ),
                  child: Icon(categoryIcon, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _TinyBadge(
                            label: transaction.category,
                            icon: categoryIcon,
                            color: categoryColor,
                          ),
                          _TinyInfo(
                            icon: Icons.schedule_rounded,
                            label: DateFormat('MMM dd, hh:mm a').format(transaction.date),
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${transaction.isIncome ? '+' : '-'}Rs ${NumberFormat('#,##0.00').format(transaction.amount)}',
                      style: TextStyle(
                        color: amountColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _TinyBadge(
                      label: transaction.isIncome ? 'Income' : 'Expense',
                      icon: transaction.isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
                      color: amountColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete transaction?'),
          content: Text('Remove "${transaction.title}" from your records?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _TinyInfo extends StatelessWidget {
  const _TinyInfo({
    required this.icon,
    required this.label,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF17303B) : const Color(0xFFEFF5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
