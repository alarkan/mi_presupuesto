import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/category.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime _selectedMonth = DateTime.now();
  bool _isBalanceVisible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
      context.read<TransactionProvider>().loadTransactions();
    });
  }

  DateTime get _monthStart =>
      DateTime(_selectedMonth.year, _selectedMonth.month, 1);
  DateTime get _monthEnd =>
      DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0, 23, 59, 59);

  Future<void> _loadMonthData() async {
    final transactionProvider = context.read<TransactionProvider>();
    await transactionProvider.loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finanzas'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month - 1,
                );
              });
              _loadMonthData();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Center(
              child: Text(
                DateFormat('MMMM yyyy', 'es').format(_selectedMonth),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month + 1,
                );
              });
              _loadMonthData();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final categoryProvider = context.read<CategoryProvider>();
          final transactionProvider = context.read<TransactionProvider>();
          await categoryProvider.loadCategories();
          await transactionProvider.loadTransactions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBalanceCard(),
              const SizedBox(height: 16),
              _buildSpendingAlerts(),
              _buildTotalsCard(),
              const SizedBox(height: 16),
              _buildExpensesChart(),
              const SizedBox(height: 16),
              _buildMonthlyEvolutionChart(),
              const SizedBox(height: 16),
              _buildStatisticsCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Consumer2<CategoryProvider, TransactionProvider>(
      builder: (context, categoryProvider, transactionProvider, child) {
        return FutureBuilder<double>(
          future: transactionProvider.getTotalByType('ingreso'),
          builder: (context, ingresosSnapshot) {
            return FutureBuilder<double>(
              future: transactionProvider.getTotalByType('gasto'),
              builder: (context, gastosSnapshot) {
                final ingresos = ingresosSnapshot.data ?? 0.0;
                final gastos = gastosSnapshot.data ?? 0.0;
                final saldo = ingresos - gastos;
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: saldo >= 0
                          ? [Colors.green.shade400, Colors.green.shade600]
                          : [Colors.red.shade400, Colors.red.shade600],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: (saldo >= 0 ? Colors.green : Colors.red)
                            .withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Card(
                    elevation: 0,
                    color: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      saldo >= 0
                                          ? Icons.account_balance_wallet
                                          : Icons.warning_amber_rounded,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Saldo Actual',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: Icon(
                                  _isBalanceVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.white,
                                  size: 26,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isBalanceVisible = !_isBalanceVisible;
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            _isBalanceVisible
                                ? NumberFormat.currency(
                                    locale: 'es',
                                    symbol: '\$',
                                  ).format(saldo)
                                : '••••••',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildBalanceItemModern(
                                  'Ingresos',
                                  ingresos,
                                  Icons.arrow_upward_rounded,
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.white.withValues(alpha: 0.3),
                                ),
                                _buildBalanceItemModern(
                                  'Gastos',
                                  gastos,
                                  Icons.arrow_downward_rounded,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSpendingAlerts() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        return FutureBuilder<Map<String, dynamic>>(
          future: _getSpendingAlerts(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox.shrink();
            }

            final alerts = snapshot.data!;
            final List<Widget> alertWidgets = [];

            // Alerta de gastos excesivos vs promedio
            if (alerts['excessiveSpending'] == true) {
              final percentage = alerts['percentageOverAverage'] as double;
              alertWidgets.add(
                _buildAlertBanner(
                  icon: Icons.trending_up,
                  title: '⚠️ Gastos por encima del promedio',
                  message:
                      'Tus gastos este mes están ${percentage.toStringAsFixed(0)}% por encima de tu promedio mensual.',
                  color: percentage > 50 ? Colors.red : Colors.orange,
                  severity: percentage > 50 ? 'high' : 'medium',
                ),
              );
            }

            // Alerta de balance negativo
            if (alerts['negativeBalance'] == true) {
              final deficit = alerts['deficit'] as double;
              alertWidgets.add(
                _buildAlertBanner(
                  icon: Icons.warning_amber_rounded,
                  title: '🚨 Balance negativo',
                  message:
                      'Tus gastos superan tus ingresos en ${NumberFormat.currency(locale: 'es', symbol: '\$').format(deficit.abs())}',
                  color: Colors.red,
                  severity: 'high',
                ),
              );
            }

            // Alerta de gastos muy bajos (posible falta de registro)
            if (alerts['unusuallyLow'] == true) {
              alertWidgets.add(
                _buildAlertBanner(
                  icon: Icons.info_outline,
                  title: 'ℹ️ Gastos inusualmente bajos',
                  message:
                      'Tus gastos este mes son muy bajos. ¿Has registrado todas tus transacciones?',
                  color: Colors.blue,
                  severity: 'info',
                ),
              );
            }

            if (alertWidgets.isEmpty) {
              return const SizedBox.shrink();
            }

            return Column(
              children: [...alertWidgets, const SizedBox(height: 16)],
            );
          },
        );
      },
    );
  }

  Widget _buildAlertBanner({
    required IconData icon,
    required String title,
    required String message,
    required Color color,
    required String severity,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _getSpendingAlerts() async {
    final transactionProvider = context.read<TransactionProvider>();

    // Obtener gastos del mes actual
    final currentMonthExpenses = await transactionProvider.getTotalByType(
      'gasto',
      start: _monthStart,
      end: _monthEnd,
    );

    final currentMonthIncome = await transactionProvider.getTotalByType(
      'ingreso',
      start: _monthStart,
      end: _monthEnd,
    );

    // Calcular promedio de gastos de los últimos 6 meses (excluyendo el actual)
    double totalPastExpenses = 0;
    int monthsWithData = 0;

    for (int i = 1; i <= 6; i++) {
      final date = DateTime.now().subtract(Duration(days: 30 * i));
      final monthStart = DateTime(date.year, date.month, 1);
      final monthEnd = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

      final expenses = await transactionProvider.getTotalByType(
        'gasto',
        start: monthStart,
        end: monthEnd,
      );

      if (expenses > 0) {
        totalPastExpenses += expenses;
        monthsWithData++;
      }
    }

    final averageExpenses = monthsWithData > 0
        ? totalPastExpenses / monthsWithData
        : 0.0;

    // Detectar alertas
    final Map<String, dynamic> alerts = {
      'excessiveSpending': false,
      'percentageOverAverage': 0.0,
      'negativeBalance': false,
      'deficit': 0.0,
      'unusuallyLow': false,
    };

    // Alerta de gastos excesivos (más del 20% sobre el promedio)
    if (averageExpenses > 0 && currentMonthExpenses > averageExpenses * 1.2) {
      alerts['excessiveSpending'] = true;
      alerts['percentageOverAverage'] =
          ((currentMonthExpenses - averageExpenses) / averageExpenses) * 100;
    }

    // Alerta de balance negativo
    final balance = currentMonthIncome - currentMonthExpenses;
    if (balance < 0) {
      alerts['negativeBalance'] = true;
      alerts['deficit'] = balance;
    }

    // Alerta de gastos inusualmente bajos (menos del 30% del promedio)
    if (averageExpenses > 0 &&
        currentMonthExpenses < averageExpenses * 0.3 &&
        currentMonthExpenses > 0) {
      alerts['unusuallyLow'] = true;
    }

    return alerts;
  }

  Widget _buildBalanceItemModern(String label, double amount, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isBalanceVisible
                ? NumberFormat.currency(
                    locale: 'es',
                    symbol: '\$',
                  ).format(amount)
                : '••••',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalsCard() {
    return Consumer2<CategoryProvider, TransactionProvider>(
      builder: (context, categoryProvider, transactionProvider, child) {
        return FutureBuilder<double>(
          future: transactionProvider.getTotalByType(
            'ingreso',
            start: _monthStart,
            end: _monthEnd,
          ),
          builder: (context, ingresosSnapshot) {
            return FutureBuilder<double>(
              future: transactionProvider.getTotalByType(
                'gasto',
                start: _monthStart,
                end: _monthEnd,
              ),
              builder: (context, gastosSnapshot) {
                final ingresos = ingresosSnapshot.data ?? 0.0;
                final gastos = gastosSnapshot.data ?? 0.0;
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.calendar_month,
                                color: Colors.blue,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Resumen del Mes',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _buildTotalRow(
                          'Total Ingresos',
                          ingresos,
                          Colors.green,
                        ),
                        const SizedBox(height: 12),
                        _buildTotalRow('Total Gastos', gastos, Colors.red),
                        const Divider(height: 32),
                        _buildTotalRow(
                          'Diferencia',
                          ingresos - gastos,
                          ingresos - gastos >= 0 ? Colors.green : Colors.red,
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildTotalRow(
    String label,
    double amount,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          _isBalanceVisible
              ? NumberFormat.currency(locale: 'es', symbol: '\$').format(amount)
              : '****',
          style: TextStyle(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesChart() {
    return Consumer2<CategoryProvider, TransactionProvider>(
      builder: (context, categoryProvider, transactionProvider, child) {
        final gastoCategories = categoryProvider.gastoCategories;
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: _getCategoryExpenses(gastoCategories),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.pie_chart_outline,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No hay gastos registrados',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            final data = snapshot.data!;
            final total = data.fold<double>(
              0.0,
              (sum, item) => sum + item['amount'],
            );
            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purple.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.pie_chart,
                            color: Colors.purple,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Gastos por Categoría',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: data.map((item) {
                            final percentage = (item['amount'] / total * 100);
                            return PieChartSectionData(
                              value: item['amount'],
                              title: '${percentage.toStringAsFixed(1)}%',
                              color: Color(item['color']),
                              radius: 80,
                              titleStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...data.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Color(item['color']),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item['name'])),
                            Text(
                              NumberFormat.currency(
                                locale: 'es',
                                symbol: '\$',
                              ).format(item['amount']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _getCategoryExpenses(
    List<Category> categories,
  ) async {
    final categoryProvider = context.read<CategoryProvider>();
    final List<Map<String, dynamic>> result = [];
    for (final category in categories) {
      if (category.id != null) {
        final categoryAmount = await categoryProvider.getCategoryTotal(
          category.id!,
          start: _monthStart,
          end: _monthEnd,
        );
        if (categoryAmount > 0) {
          result.add({
            'name': category.name,
            'amount': categoryAmount,
            'color': category.color,
          });
        }
      }
    }
    // Ordenar de mayor a menor por monto
    result.sort((a, b) => b['amount'].compareTo(a['amount']));
    return result;
  }

  Widget _buildMonthlyEvolutionChart() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        return FutureBuilder<List<Map<String, double>>>(
          future: _getMonthlyEvolution(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.show_chart,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No hay datos suficientes para mostrar',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            final data = snapshot.data!;
            final maxValue = data.isNotEmpty
                ? data
                      .map(
                        (e) => e['ingresos']! > e['gastos']!
                            ? e['ingresos']!
                            : e['gastos']!,
                      )
                      .reduce((a, b) => a > b ? a : b)
                : 1000.0;
            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.trending_up,
                            color: Colors.orange,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Evolución Mensual',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: maxValue * 1.2,
                          barGroups: data.asMap().entries.map((entry) {
                            final index = entry.key;
                            final values = entry.value;
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: values['ingresos']!,
                                  color: Colors.green,
                                  width: 16,
                                ),
                                BarChartRodData(
                                  toY: values['gastos']!,
                                  color: Colors.red,
                                  width: 16,
                                ),
                              ],
                            );
                          }).toList(),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() < data.length) {
                                    final month = DateTime.now().subtract(
                                      Duration(
                                        days:
                                            30 *
                                            (data.length - 1 - value.toInt()),
                                      ),
                                    );
                                    return Text(
                                      DateFormat('MMM', 'es').format(month),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLegendItem(Colors.green, 'Ingresos'),
                        const SizedBox(width: 24),
                        _buildLegendItem(Colors.red, 'Gastos'),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }

  Future<List<Map<String, double>>> _getMonthlyEvolution() async {
    final transactionProvider = context.read<TransactionProvider>();
    final List<Map<String, double>> result = [];
    for (int i = 5; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: 30 * i));
      final monthStart = DateTime(date.year, date.month, 1);
      final monthEnd = DateTime(date.year, date.month + 1, 0, 23, 59, 59);
      final ingresos = await transactionProvider.getTotalByType(
        'ingreso',
        start: monthStart,
        end: monthEnd,
      );
      final gastos = await transactionProvider.getTotalByType(
        'gasto',
        start: monthStart,
        end: monthEnd,
      );
      result.add({'ingresos': ingresos, 'gastos': gastos});
    }
    return result;
  }

  Widget _buildStatisticsCard() {
    return Consumer2<CategoryProvider, TransactionProvider>(
      builder: (context, categoryProvider, transactionProvider, child) {
        return FutureBuilder<Map<String, double>>(
          future: _getStatistics(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Card(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final stats = snapshot.data!;
            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.teal.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.analytics,
                            color: Colors.teal,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Estadísticas',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildStatRow(
                      'Promedio Mensual de Ingresos',
                      stats['promedioIngresos'] ?? 0.0,
                      Colors.green,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Promedio Mensual de Gastos',
                      stats['promedioGastos'] ?? 0.0,
                      Colors.red,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Estimación de Ahorro Mensual',
                      stats['ahorroEstimado'] ?? 0.0,
                      Colors.blue,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatRow(String label, double value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label)),
        Text(
          NumberFormat.currency(locale: 'es', symbol: '\$').format(value),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Future<Map<String, double>> _getStatistics() async {
    final transactionProvider = context.read<TransactionProvider>();
    final List<double> ingresosMensuales = [];
    final List<double> gastosMensuales = [];
    for (int i = 5; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: 30 * i));
      final monthStart = DateTime(date.year, date.month, 1);
      final monthEnd = DateTime(date.year, date.month + 1, 0, 23, 59, 59);
      final ingresos = await transactionProvider.getTotalByType(
        'ingreso',
        start: monthStart,
        end: monthEnd,
      );
      final gastos = await transactionProvider.getTotalByType(
        'gasto',
        start: monthStart,
        end: monthEnd,
      );
      ingresosMensuales.add(ingresos);
      gastosMensuales.add(gastos);
    }
    final promedioIngresos = ingresosMensuales.isNotEmpty
        ? ingresosMensuales.reduce((a, b) => a + b) / ingresosMensuales.length
        : 0.0;
    final promedioGastos = gastosMensuales.isNotEmpty
        ? gastosMensuales.reduce((a, b) => a + b) / gastosMensuales.length
        : 0.0;
    final ahorroEstimado = promedioIngresos - promedioGastos;
    return {
      'promedioIngresos': promedioIngresos,
      'promedioGastos': promedioGastos,
      'ahorroEstimado': ahorroEstimado,
    };
  }
}
