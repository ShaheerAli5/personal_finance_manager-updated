import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({this.transaction, super.key});

  final TransactionModel? transaction;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  bool _isIncome = false;
  String _selectedCategory = 'General';
  DateTime _selectedDateTime = DateTime.now();

  static const _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Health',
    'Education',
    'Salary',
    'Business',
    'General',
  ];

  static const _quickAmounts = [250, 500, 1000, 2500, 5000, 10000];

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
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    if (transaction != null) {
      _titleController.text = transaction.title;
      _amountController.text = transaction.amount.toStringAsFixed(0);
      _isIncome = transaction.isIncome;
      _selectedCategory = transaction.category;
      _selectedDateTime = transaction.date;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = _isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _isIncome
                ? (isDark
                    ? const [Color(0xFF07141B), Color(0xFF0F2D26), Color(0xFF06131A)]
                    : const [Color(0xFFF4FFFB), Color(0xFFE5FBF4), Color(0xFFF6FBFF)])
                : (isDark
                    ? const [Color(0xFF18100E), Color(0xFF341A17), Color(0xFF110B0A)]
                    : const [Color(0xFFFFF7F3), Color(0xFFFFEEE8), Color(0xFFF7FAFF)]),
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.transaction == null ? 'Create Transaction' : 'Edit Transaction',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _PreviewCard(
                  isIncome: _isIncome,
                  title: _titleController.text,
                  category: _selectedCategory,
                  amount: double.tryParse(_amountController.text) ?? 0,
                  dateTime: _selectedDateTime,
                  icon: _categoryIcons[_selectedCategory] ?? Icons.widgets_rounded,
                  color: _categoryColors[_selectedCategory] ?? accent,
                ),
                const SizedBox(height: 18),
                _buildTypeToggle(isDark),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _titleController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'Salary, groceries, rent, side project...',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Please enter a title' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    hintText: '0.00',
                    prefixIcon: Icon(Icons.currency_rupee_rounded),
                  ),
                  validator: (value) {
                    final amount = double.tryParse(value ?? '');
                    if (amount == null || amount <= 0) {
                      return 'Please enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _quickAmounts.map((amount) {
                    final selected = _amountController.text == amount.toString();
                    return ChoiceChip(
                      label: Text('Rs $amount'),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _amountController.text = amount.toString());
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Choose category',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.65,
                  ),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = _selectedCategory == category;
                    final color = _categoryColors[category] ?? accent;

                    return InkWell(
                      onTap: () => setState(() => _selectedCategory = category),
                      borderRadius: BorderRadius.circular(24),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: selected
                              ? LinearGradient(
                                  colors: [color.withAlpha(42), color.withAlpha(20)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: selected
                              ? null
                              : (isDark ? const Color(0xFF10212B) : Colors.white),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: selected
                                ? color
                                : (isDark ? const Color(0xFF23404D) : const Color(0xFFDCE8F2)),
                            width: selected ? 1.8 : 1.2,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: color.withAlpha(28),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(_categoryIcons[category], color: color),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  category,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: selected ? color : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.calendar_month_rounded,
                        label: 'Date',
                        value: DateFormat('MMM dd, yyyy').format(_selectedDateTime),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.access_time_rounded,
                        label: 'Time',
                        value: DateFormat('hh:mm a').format(_selectedDateTime),
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isIncome
                          ? const [Color(0xFF14B8A6), Color(0xFF0F766E)]
                          : const [Color(0xFFF97316), Color(0xFFEF4444)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withAlpha(70),
                        blurRadius: 20,
                        offset: const Offset(0, 14),
                        spreadRadius: -10,
                      ),
                    ],
                  ),
                  child: FilledButton(
                    onPressed: _saveTransaction,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: Text(
                      widget.transaction == null ? 'Save Transaction' : 'Update Transaction',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeToggle(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10212B) : Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TypeButton(
              selected: _isIncome,
              label: 'Income',
              icon: Icons.south_west_rounded,
              color: const Color(0xFF10B981),
              onTap: () => setState(() => _isIncome = true),
            ),
          ),
          Expanded(
            child: _TypeButton(
              selected: !_isIncome,
              label: 'Expense',
              icon: Icons.north_east_rounded,
              color: const Color(0xFFEF4444),
              onTap: () => setState(() => _isIncome = false),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) {
      return;
    }

    setState(() {
      _selectedDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (picked == null) {
      return;
    }

    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _saveTransaction() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final transaction = TransactionModel(
      id: widget.transaction?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text),
      category: _selectedCategory,
      date: _selectedDateTime,
      isIncome: _isIncome,
    );

    final provider = context.read<TransactionProvider>();
    if (widget.transaction == null) {
      provider.addTransaction(transaction);
    } else {
      provider.updateTransaction(transaction);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.transaction == null ? 'Transaction saved successfully.' : 'Transaction updated successfully.',
        ),
      ),
    );
    Navigator.pop(context);
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.isIncome,
    required this.title,
    required this.category,
    required this.amount,
    required this.dateTime,
    required this.icon,
    required this.color,
  });

  final bool isIncome;
  final String title;
  final String category;
  final double amount;
  final DateTime dateTime;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isIncome
              ? const [Color(0xFF0F766E), Color(0xFF14B8A6), Color(0xFF5EEAD4)]
              : const [Color(0xFF9A3412), Color(0xFFF97316), Color(0xFFF59E0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(80),
            blurRadius: 22,
            offset: const Offset(0, 14),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const Spacer(),
              Text(
                category,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            title.isEmpty ? 'Preview your transaction' : title,
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'Rs ${NumberFormat('#,##0.00').format(amount)}',
            style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Text(
            DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime),
            style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.selected,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(colors: [color, color.withAlpha(190)])
              : null,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : null,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).inputDecorationTheme.fillColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
