import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monthlyEntries = provider.monthlyData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final expenseEntries = provider.categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        const Text(
          'Spending Intelligence',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'Track trends, watch your strongest categories, and spot financial momentum fast.',
          style: TextStyle(color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C)),
        ),
        const SizedBox(height: 22),
        _ChartCard(
          isDark: isDark,
          title: 'Monthly Net Flow',
          subtitle: 'Income minus expenses by month',
          child: monthlyEntries.isEmpty
              ? const _EmptyChartLabel(label: 'Add transactions to reveal monthly flow.')
              : SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: _smartInterval(monthlyEntries),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= monthlyEntries.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  monthlyEntries[index].key.substring(5),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var index = 0; index < monthlyEntries.length; index++)
                          BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: monthlyEntries[index].value,
                                width: 20,
                                borderRadius: BorderRadius.circular(8),
                                gradient: LinearGradient(
                                  colors: monthlyEntries[index].value >= 0
                                      ? const [Color(0xFF14B8A6), Color(0xFF0F766E)]
                                      : const [Color(0xFFF97316), Color(0xFFEA580C)],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 18),
        _ChartCard(
          isDark: isDark,
          title: 'Expense Distribution',
          subtitle: 'Where your money is going',
          child: expenseEntries.isEmpty
              ? const _EmptyChartLabel(label: 'Your expense categories will appear here.')
              : SizedBox(
                  height: 240,
                  child: Row(
                    children: [
                      Expanded(
                        child: PieChart(
                          PieChartData(
                            centerSpaceRadius: 46,
                            sectionsSpace: 4,
                            sections: [
                              for (var index = 0; index < expenseEntries.length && index < 5; index++)
                                PieChartSectionData(
                                  value: expenseEntries[index].value,
                                  color: _chartColors[index],
                                  radius: 54,
                                  title: '',
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var index = 0; index < expenseEntries.length && index < 5; index++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: _chartColors[index],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        expenseEntries[index].key,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final bool isDark;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10212B) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? const Color(0xFF23404D) : const Color(0xFFDCE8F2),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF8AA4B8)).withAlpha(20),
            blurRadius: 18,
            offset: const Offset(0, 12),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(color: isDark ? const Color(0xFF9FB3C8) : const Color(0xFF58748C)),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _EmptyChartLabel extends StatelessWidget {
  const _EmptyChartLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

double _smartInterval(List<MapEntry<String, double>> entries) {
  final max = entries.map((entry) => entry.value.abs()).fold<double>(0, (a, b) => a > b ? a : b);
  if (max <= 1000) {
    return 500;
  }
  if (max <= 5000) {
    return 1000;
  }
  return max / 4;
}

const _chartColors = [
  Color(0xFF14B8A6),
  Color(0xFFF59E0B),
  Color(0xFF3B82F6),
  Color(0xFF8B5CF6),
  Color(0xFFEF4444),
];
