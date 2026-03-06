import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/category.dart';
import '../widgets/category_form_dialog.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String _selectedType = 'gasto';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      body: Consumer2<CategoryProvider, TransactionProvider>(
        builder: (context, categoryProvider, transactionProvider, child) {
          if (categoryProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = _selectedType == 'gasto'
              ? categoryProvider.gastoCategories
              : categoryProvider.ingresoCategories;

          return Column(
            children: [
              // Selector de tipo
              Padding(
                padding: const EdgeInsets.all(16),
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'gasto', label: Text('Gastos')),
                    ButtonSegment(value: 'ingreso', label: Text('Ingresos')),
                  ],
                  selected: {_selectedType},
                  onSelectionChanged: (Set<String> selection) {
                    setState(() => _selectedType = selection.first);
                  },
                ),
              ),
              // Lista de categorías
              Expanded(
                child: categories.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.category,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No hay categorías registradas',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await categoryProvider.loadCategories();
                          await transactionProvider.loadTransactions();
                        },
                        child: ListView.builder(
                          itemCount: categories.length,
                          padding: const EdgeInsets.all(8),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return _buildCategoryCard(
                              category,
                              categoryProvider,
                              transactionProvider,
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(null),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryCard(
    Category category,
    CategoryProvider categoryProvider,
    TransactionProvider transactionProvider,
  ) {
    return FutureBuilder<double>(
      future: categoryProvider.getCategoryTotal(
        category.id!,
        start: DateTime(DateTime.now().year, DateTime.now().month, 1),
        end: DateTime.now(),
      ),
      builder: (context, snapshot) {
        final total = snapshot.data ?? 0.0;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(category.color).withValues(alpha: 0.2),
              child: Icon(Icons.category, color: Color(category.color)),
            ),
            title: Text(
              category.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Total: ${NumberFormat.currency(locale: 'es', symbol: '\$').format(total)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showCategoryDialog(category),
                  color: Colors.blue,
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _confirmDelete(category, categoryProvider),
                  color: Colors.red,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCategoryDialog(Category? category) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) =>
          CategoryFormDialog(category: category, defaultType: _selectedType),
    );

    if (result == true && mounted) {
      final message = category == null
          ? '✅ Categoría creada exitosamente'
          : '✅ Categoría actualizada exitosamente';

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

  void _confirmDelete(Category category, CategoryProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Categoría'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar esta categoría? Las transacciones asociadas no se eliminarán.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await provider.deleteCategory(category.id!);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.delete_outline, color: Colors.white),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text('🗑️ Categoría eliminada exitosamente'),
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
}
