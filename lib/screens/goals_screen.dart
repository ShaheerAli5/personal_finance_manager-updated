import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/goal_model.dart';
import '../providers/transaction_provider.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goals = [...provider.goals]..sort((a, b) => a.targetDate.compareTo(b.targetDate));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Savings Goals',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _showGoalDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Goal'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Keep important targets visible and update progress as you save.',
          style: TextStyle(color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C)),
        ),
        const SizedBox(height: 22),
        if (goals.isEmpty)
          _GoalsEmptyState(onAdd: () => _showGoalDialog(context))
        else
          ...goals.map((goal) {
            final progress =
                goal.targetAmount == 0 ? 0.0 : (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? const [Color(0xFF10212B), Color(0xFF12303A)]
                        : const [Colors.white, Color(0xFFF2FBF9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isDark ? const Color(0xFF23404D) : const Color(0xFFDCE8F2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF14B8A6).withAlpha(18),
                      blurRadius: 18,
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
                                goal.title,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Target by ${DateFormat('MMM dd, yyyy').format(goal.targetDate)}',
                                style: TextStyle(
                                  color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => provider.deleteGoal(goal.id),
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Rs ${_fmt(goal.currentAmount)} / Rs ${_fmt(goal.targetAmount)}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        minHeight: 12,
                        value: progress,
                        backgroundColor: isDark ? const Color(0xFF17303B) : const Color(0xFFE5EEF5),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF14B8A6)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}% completed',
                      style: const TextStyle(
                        color: Color(0xFF14B8A6),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () => _showContributionDialog(context, goal),
                      icon: const Icon(Icons.savings_outlined),
                      label: const Text('Add savings'),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  void _showGoalDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 90));

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Create Goal'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Goal Name'),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Enter a goal name' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: targetController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Target Amount'),
                      validator: (value) => double.tryParse(value ?? '') == null ? 'Enter a valid amount' : null,
                    ),
                    const SizedBox(height: 14),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Target Date'),
                      subtitle: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                      trailing: const Icon(Icons.event_outlined),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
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

                    context.read<TransactionProvider>().addGoal(
                          GoalModel(
                            id: const Uuid().v4(),
                            title: titleController.text.trim(),
                            targetAmount: double.parse(targetController.text),
                            currentAmount: 0,
                            targetDate: selectedDate,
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

  void _showContributionDialog(BuildContext context, GoalModel goal) {
    final contributionController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add to ${goal.title}'),
          content: TextField(
            controller: contributionController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(contributionController.text);
                if (amount == null || amount <= 0) {
                  return;
                }

                context.read<TransactionProvider>().addToGoal(goal.id, amount);
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}

class _GoalsEmptyState extends StatelessWidget {
  const _GoalsEmptyState({required this.onAdd});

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
          const Icon(Icons.flag_rounded, size: 56),
          const SizedBox(height: 16),
          const Text(
            'No goals yet',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          const Text(
            'Create a savings target for emergencies, travel, gadgets, or anything you want to fund next.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add goal'),
          ),
        ],
      ),
    );
  }
}

String _fmt(double value) => NumberFormat('#,##0.00').format(value);
