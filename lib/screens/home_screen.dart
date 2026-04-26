import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';
import 'budgets_screen.dart';
import 'goals_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final provider = context.watch<TransactionProvider>();
    final isDark = themeProvider.isDarkMode;

    final pages = [
      _OverviewTab(
        provider: provider,
        isDark: isDark,
        onOpenFilters: () => _showFilterSheet(context, provider),
        onAddTransaction: _openAddTransaction,
      ),
      const StatisticsScreen(),
      const BudgetsScreen(),
      const GoalsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [
                    Color(0xFF07141B),
                    Color(0xFF0B1D27),
                    Color(0xFF06131A),
                  ]
                : const [
                    Color(0xFFF1F8FF),
                    Color(0xFFE7F6F4),
                    Color(0xFFF9FBFD),
                  ],
          ),
        ),
        child: SafeArea(child: pages[_currentIndex]),
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openAddTransaction,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Entry'),
            )
          : null,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: NavigationBar(
            height: 76,
            selectedIndex: _currentIndex,
            backgroundColor: isDark
                ? const Color(0xCC10212B)
                : const Color(0xF7FFFFFF),
            indicatorColor: const Color(0xFF14B8A6).withAlpha(36),
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.stacked_bar_chart_outlined),
                selectedIcon: Icon(Icons.stacked_bar_chart_rounded),
                label: 'Insights',
              ),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                label: 'Budgets',
              ),
              NavigationDestination(
                icon: Icon(Icons.flag_outlined),
                selectedIcon: Icon(Icons.flag_rounded),
                label: 'Goals',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAddTransaction() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddTransactionScreen()));
  }

  void _showFilterSheet(BuildContext context, TransactionProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF10212B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF23404D)
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Refine Transactions',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 20),
              const Text('Type', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: ['All', 'Income', 'Expense'].map((type) {
                  return FilterChip(
                    label: Text(type),
                    selected: provider.selectedFilter == type,
                    onSelected: (_) => provider.setFilter(type),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text(
                'Category',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: ['All', ...provider.categories].map((category) {
                  return FilterChip(
                    label: Text(category),
                    selected: provider.selectedCategory == category,
                    onSelected: (_) => provider.setCategory(category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: provider.selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (pickedDate != null) {
                          provider.setDate(pickedDate);
                        }
                      },
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        provider.selectedDate == null
                            ? 'Pick Date'
                            : DateFormat(
                                'MMM dd, yyyy',
                              ).format(provider.selectedDate!),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () {
                        provider.clearFilters();
                        Navigator.pop(context);
                      },
                      child: const Text('Clear Filters'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.provider,
    required this.isDark,
    required this.onOpenFilters,
    required this.onAddTransaction,
  });

  final TransactionProvider provider;
  final bool isDark;
  final VoidCallback onOpenFilters;
  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    final hasFilters =
        provider.selectedFilter != 'All' ||
        provider.selectedCategory != 'All' ||
        provider.selectedDate != null;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeaderRow(isDark: isDark, onOpenFilters: onOpenFilters),
                const SizedBox(height: 20),
                _HeroBalanceCard(provider: provider, isDark: isDark),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Income',
                        amount: provider.totalIncome,
                        caption: 'Money in',
                        color: const Color(0xFF10B981),
                        icon: Icons.south_west_rounded,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Expenses',
                        amount: provider.totalExpense,
                        caption: 'Money out',
                        color: const Color(0xFFEF4444),
                        icon: Icons.north_east_rounded,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _SpotlightPanel(provider: provider, isDark: isDark),
                const SizedBox(height: 18),
                _QuickActionsRow(
                  isDark: isDark,
                  onAddTransaction: onAddTransaction,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Recent Activity',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (hasFilters)
                      TextButton(
                        onPressed: provider.clearFilters,
                        child: const Text('Reset'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        if (provider.filteredTransactions.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              child: _EmptyTransactionsState(
                onAddTransaction: onAddTransaction,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverList.separated(
              itemBuilder: (context, index) {
                return TransactionTile(provider.filteredTransactions[index]);
              },
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemCount: provider.filteredTransactions.length,
            ),
          ),
      ],
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.isDark, required this.onOpenFilters});

  final bool isDark;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart Money Flow',
                style: TextStyle(
                  color: isDark ? Colors.white70 : const Color(0xFF33516B),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Personal Finance Manager',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
        _GlassIconButton(
          icon: Icons.filter_alt_outlined,
          isDark: isDark,
          onTap: onOpenFilters,
        ),
        const SizedBox(width: 10),
        _GlassIconButton(
          icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          isDark: isDark,
          onTap: themeProvider.toggleTheme,
        ),
      ],
    );
  }
}

class _HeroBalanceCard extends StatelessWidget {
  const _HeroBalanceCard({required this.provider, required this.isDark});

  final TransactionProvider provider;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final totalBalance = provider.totalBalance;
    final balancePositive = totalBalance >= 0;
    final glow = balancePositive
        ? const Color(0xFF14B8A6)
        : const Color(0xFFF97316);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: balancePositive
              ? const [Color(0xFF0F766E), Color(0xFF14B8A6), Color(0xFF5EEAD4)]
              : const [Color(0xFF9A3412), Color(0xFFEA580C), Color(0xFFF59E0B)],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: glow.withAlpha(90),
            blurRadius: 28,
            offset: const Offset(0, 16),
            spreadRadius: -6,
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
                  color: Colors.white.withAlpha(34),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  balancePositive
                      ? Icons.auto_graph_rounded
                      : Icons.show_chart_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(32),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  balancePositive ? 'Healthy balance' : 'Needs attention',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const Text(
            'Total Balance',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Rs ${_currency(provider.totalBalance)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.4,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: 'This month in',
                  value: provider.thisMonthIncome,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMetric(
                  label: 'This month out',
                  value: provider.thisMonthExpense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(22),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withAlpha(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            'Rs ${_currency(value)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.caption,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  final String title;
  final double amount;
  final String caption;
  final Color color;
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _panelDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(28),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: TextStyle(
              color: _mutedText(isDark),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Rs ${_currency(amount)}',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: TextStyle(color: _mutedText(isDark), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPanel extends StatelessWidget {
  const _SpotlightPanel({required this.provider, required this.isDark});

  final TransactionProvider provider;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final topCategories = provider.topCategories;
    final monthBalance = provider.thisMonthIncome - provider.thisMonthExpense;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _panelDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Insights Spotlight',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color:
                      (monthBalance >= 0
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444))
                          .withAlpha(24),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  monthBalance >= 0 ? 'Up this month' : 'Down this month',
                  style: TextStyle(
                    color: monthBalance >= 0
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _InsightTile(
                  label: 'Transactions',
                  value: provider.transactions.length.toString(),
                  color: const Color(0xFF14B8A6),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InsightTile(
                  label: 'Top category',
                  value: topCategories.isEmpty
                      ? 'None yet'
                      : topCategories.first.key,
                  color: const Color(0xFFF59E0B),
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String value;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withAlpha(28), color.withAlpha(8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withAlpha(36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: _mutedText(isDark), fontSize: 12),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.isDark,
    required this.onAddTransaction,
  });

  final bool isDark;
  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'New income',
            icon: Icons.add_card_rounded,
            color: const Color(0xFF10B981),
            isDark: isDark,
            onTap: onAddTransaction,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            label: 'New expense',
            icon: Icons.remove_circle_outline_rounded,
            color: const Color(0xFFEF4444),
            isDark: isDark,
            onTap: onAddTransaction,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF10212B) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withAlpha(42)),
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(24),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(28),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTransactionsState extends StatelessWidget {
  const _EmptyTransactionsState({required this.onAddTransaction});

  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.wallet_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'No transactions yet',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Text(
            'Add your first income or expense to unlock charts, budgets, and savings tracking.',
            style: TextStyle(
              color: _mutedText(
                Theme.of(context).brightness == Brightness.dark,
              ),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAddTransaction,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create your first entry'),
          ),
        ],
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withAlpha(12)
                : Colors.white.withAlpha(210),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon),
        ),
      ),
    );
  }
}

BoxDecoration _panelDecoration(bool isDark) {
  return BoxDecoration(
    color: isDark ? const Color(0xFF10212B) : Colors.white,
    borderRadius: BorderRadius.circular(30),
    border: Border.all(
      color: isDark ? const Color(0xFF23404D) : const Color(0xFFDCE8F2),
    ),
    boxShadow: [
      BoxShadow(
        color: (isDark ? Colors.black : const Color(0xFF8AA4B8)).withAlpha(20),
        blurRadius: 22,
        offset: const Offset(0, 12),
        spreadRadius: -10,
      ),
    ],
  );
}

Color _mutedText(bool isDark) {
  return isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C);
}

String _currency(double value) {
  return NumberFormat('#,##0.00').format(value);
}
