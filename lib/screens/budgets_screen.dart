import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/budget_model.dart';
import '../providers/transaction_provider.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final budgets = [...provider.budgets]..sort((a, b) => a.category.compareTo(b.category));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Budget Control',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _showBudgetDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Budget'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Set category limits and compare them with your live monthly spending.',
          style: TextStyle(color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C)),
        ),
        const SizedBox(height: 22),
        if (budgets.isEmpty)
          _BudgetEmptyState(onAdd: () => _showBudgetDialog(context))
        else
          ...budgets.map((budget) {
            final spent = provider.getBudgetSpent(budget.category, budget.month);
            final progress = budget.limit == 0 ? 0.0 : (spent / budget.limit).clamp(0.0, 1.0);
            final exceeded = spent > budget.limit;
            final accent = exceeded ? const Color(0xFFEF4444) : const Color(0xFF14B8A6);

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF10212B) : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: exceeded
                        ? const Color(0xFFEF4444).withAlpha(70)
                        : (isDark ? const Color(0xFF23404D) : const Color(0xFFDCE8F2)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withAlpha(18),
                      blurRadius: 16,
                      offset: const Offset(0, 12),
                      spreadRadius: -10,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                budget.category,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('MMMM yyyy').format(budget.month),
                                style: TextStyle(
                                  color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => provider.deleteBudget(budget.id),
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _BudgetAmount(
                            label: 'Budget',
                            value: budget.limit,
                            color: const Color(0xFF3B82F6),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _BudgetAmount(
                            label: 'Spent',
                            value: spent,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        minHeight: 12,
                        value: progress,
                        backgroundColor: isDark ? const Color(0xFF17303B) : const Color(0xFFE5EEF5),
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      exceeded
                          ? 'Budget exceeded by Rs ${_format(spent - budget.limit)}'
                          : 'Remaining Rs ${_format(budget.limit - spent)}',
                      style: TextStyle(color: accent, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  void _showBudgetDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final categoryController = TextEditingController();
    final amountController = TextEditingController();
    DateTime selectedMonth = DateTime.now();

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Create Budget'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: categoryController,
                      decoration: const InputDecoration(labelText: 'Category'),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Enter a category' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Budget Amount'),
                      validator: (value) => double.tryParse(value ?? '') == null ? 'Enter a valid amount' : null,
                    ),
                    const SizedBox(height: 14),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Month'),
                      subtitle: Text(DateFormat('MMMM yyyy').format(selectedMonth)),
                      trailing: const Icon(Icons.calendar_month_outlined),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedMonth,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            selectedMonth = DateTime(picked.year, picked.month);
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    context.read<TransactionProvider>().addBudget(
                          BudgetModel(
                            id: const Uuid().v4(),
                            category: categoryController.text.trim(),
                            limit: double.parse(amountController.text),
                            month: DateTime(selectedMonth.year, selectedMonth.month),
                          ),
                        );
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _BudgetAmount extends StatelessWidget {
  const _BudgetAmount({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 6),
          Text(
            'Rs ${_format(value)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ],
      ),
    );
  }
}

class _BudgetEmptyState extends StatelessWidget {
  const _BudgetEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          const Icon(Icons.account_balance_wallet_rounded, size: 56),
          const SizedBox(height: 16),
          const Text(
            'No budgets yet',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          const Text(
            'Create a monthly limit to start comparing planned spending with actual expenses.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add budget'),
          ),
        ],
      ),
    );
  }
}

String _format(double value) => NumberFormat('#,##0.00').format(value);
