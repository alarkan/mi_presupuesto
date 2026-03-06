import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../widgets/transaction_form_dialog.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String? _selectedType;
  int? _selectedCategoryId;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    // Asegurar que el último día no sea posterior a hoy
    final endDate = lastDayOfMonth.isAfter(now) ? now : lastDayOfMonth;

    _selectedDateRange = DateTimeRange(start: firstDayOfMonth, end: endDate);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<TransactionProvider>();
      provider.setFilterDateRange(_selectedDateRange);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Consumer2<TransactionProvider, CategoryProvider>(
        builder: (context, transactionProvider, categoryProvider, child) {
          if (transactionProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = transactionProvider.transactions;

          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No hay transacciones registradas',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await transactionProvider.loadTransactions();
              await categoryProvider.loadCategories();
            },
            child: ListView.builder(
              itemCount: transactions.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final category = categoryProvider.getCategoryById(
                  transaction.categoryId,
                );

                return _buildTransactionCard(
                  transaction,
                  category,
                  transactionProvider,
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTransactionDialog(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTransactionCard(
    Transaction transaction,
    Category? category,
    TransactionProvider provider,
  ) {
    final isGasto = transaction.type == 'gasto';
    final color = isGasto ? Colors.red : Colors.green;
    final icon = isGasto ? Icons.arrow_downward : Icons.arrow_upward;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icono de categoría
            CircleAvatar(
              backgroundColor: category != null
                  ? Color(category.color).withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.2),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),

            // Contenido principal (categoría, descripción, fecha)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre de categoría con overflow controlado
                  Text(
                    category?.name ?? 'Sin categoría',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Descripción si existe
                  if (transaction.description != null &&
                      transaction.description!.isNotEmpty) ...[
                    Text(
                      transaction.description!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                  ],

                  // Fecha
                  Text(
                    DateFormat('dd/MM/yyyy', 'es').format(transaction.date),
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Columna derecha: monto y acciones
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Monto
                Text(
                  '${isGasto ? '-' : '+'}${NumberFormat.currency(locale: 'es', symbol: '\$').format(transaction.amount)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),

                // Botones de acción
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: () =>
                          _showTransactionDialog(context, transaction),
                      color: Colors.blue,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 18),
                      onPressed: () => _confirmDelete(transaction, provider),
                      color: Colors.red,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showTransactionDialog(
    BuildContext context,
    Transaction? transaction,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => TransactionFormDialog(transaction: transaction),
    );

    // Mostrar mensaje de confirmación si la operación fue exitosa
    if (result == true && context.mounted) {
      final message = transaction == null
          ? '✅ Transacción creada exitosamente'
          : '✅ Transacción actualizada exitosamente';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _confirmDelete(Transaction transaction, TransactionProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Transacción'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar esta transacción?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await provider.deleteTransaction(transaction.id!);
              if (context.mounted) {
                Navigator.pop(context);

                // Mostrar mensaje de confirmación
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.white),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text('🗑️ Transacción eliminada exitosamente'),
                        ),
                      ],
                    ),
                    backgroundColor: Colors.red.shade600,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => _FilterDialog(
        selectedType: _selectedType,
        selectedCategoryId: _selectedCategoryId,
        selectedDateRange: _selectedDateRange,
        onApply: (type, categoryId, dateRange) {
          setState(() {
            _selectedType = type;
            _selectedCategoryId = categoryId;
            _selectedDateRange = dateRange;
          });

          final provider = context.read<TransactionProvider>();
          provider.setFilterType(type);
          provider.setFilterCategory(categoryId?.toString());
          provider.setFilterDateRange(dateRange);

          Navigator.pop(context);
        },
        onClear: () {
          setState(() {
            _selectedType = null;
            _selectedCategoryId = null;
            _selectedDateRange = null;
          });

          final provider = context.read<TransactionProvider>();
          provider.clearFilters();

          Navigator.pop(context);
        },
      ),
    );
  }
}

class _FilterDialog extends StatefulWidget {
  final String? selectedType;
  final int? selectedCategoryId;
  final DateTimeRange? selectedDateRange;
  final Function(String?, int?, DateTimeRange?) onApply;
  final VoidCallback onClear;

  const _FilterDialog({
    required this.selectedType,
    required this.selectedCategoryId,
    required this.selectedDateRange,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  String? _type;
  int? _categoryId;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _type = widget.selectedType;
    _categoryId = widget.selectedCategoryId;
    _dateRange = widget.selectedDateRange;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, child) {
        return AlertDialog(
          title: const Text('Filtros'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RadioGroup<String>(
                  groupValue: _type ?? '',
                  onChanged: (value) =>
                      setState(() => _type = value == '' ? null : value),
                  child: Column(
                    children: [
                      RadioMenuButton<String>(
                        groupValue: 'ingreso',
                        value: 'ingreso',
                        child: const Text('Ingreso'),
                        onChanged: (value) => setState(() => _type = value),
                      ),
                      RadioMenuButton<String>(
                        groupValue: 'gasto',
                        value: 'gasto',
                        child: const Text('Gasto'),
                        onChanged: (value) => setState(() => _type = value),
                      ),
                      RadioMenuButton<String>(
                        groupValue: '',
                        value: '',
                        child: const Text('Todos'),
                        onChanged: (value) => setState(() => _type = value),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                const Text(
                  'Categoría:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                DropdownButtonFormField<int>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Seleccionar categoría',
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    ...categoryProvider.categories.map(
                      (cat) => DropdownMenuItem(
                        value: cat.id,
                        child: Text(cat.name),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _categoryId = value),
                ),
                const Divider(),
                const Text(
                  'Rango de fechas:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ListTile(
                  title: Text(
                    _dateRange == null
                        ? 'Seleccionar rango'
                        : '${DateFormat('dd/MM/yyyy', 'es').format(_dateRange!.start)} - ${DateFormat('dd/MM/yyyy', 'es').format(_dateRange!.end)}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final range = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDateRange: _dateRange,
                      locale: const Locale('es'),
                    );
                    if (range != null) {
                      setState(() => _dateRange = range);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: widget.onClear, child: const Text('Limpiar')),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => widget.onApply(_type, _categoryId, _dateRange),
              child: const Text('Aplicar'),
            ),
          ],
        );
      },
    );
  }
}
