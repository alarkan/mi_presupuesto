import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Cómo usar la aplicación',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInstructionStep(
                    icon: Icons.category,
                    title: '1. Crea tus categorías',
                    description:
                        'Ve a la pestaña "Categorías" y crea categorías personalizadas para organizar tus gastos e ingresos (ej: Comida, Transporte, Salario).',
                  ),
                  const SizedBox(height: 16),
                  _buildInstructionStep(
                    icon: Icons.add_circle,
                    title: '2. Registra transacciones',
                    description:
                        'Toca el botón "+" en la pantalla de Transacciones para agregar ingresos o gastos. Selecciona la categoría, monto y fecha.',
                  ),
                  const SizedBox(height: 16),
                  _buildInstructionStep(
                    icon: Icons.dashboard,
                    title: '3. Visualiza tu balance',
                    description:
                        'En el Dashboard verás un resumen de tus ingresos, gastos y balance total. También puedes ver gráficos de tus gastos por categoría.',
                  ),
                  const SizedBox(height: 16),
                  _buildInstructionStep(
                    icon: Icons.filter_list,
                    title: '4. Filtra tus datos',
                    description:
                        'Usa los filtros para ver transacciones por tipo, categoría o rango de fechas. Por defecto se muestra el mes actual.',
                  ),
                  const SizedBox(height: 16),
                  _buildInstructionStep(
                    icon: Icons.visibility,
                    title: '5. Oculta información sensible',
                    description:
                        'Toca el ícono del ojo en el Dashboard para ocultar o mostrar los montos de tu balance.',
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Información',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Consumer2<CategoryProvider, TransactionProvider>(
            builder: (context, categoryProvider, transactionProvider, child) {
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.category),
                      title: const Text('Total de Categorías'),
                      trailing: Text(
                        '${categoryProvider.categories.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.receipt_long),
                      title: const Text('Total de Transacciones'),
                      trailing: Text(
                        '${transactionProvider.transactions.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Acciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.refresh),
                  title: const Text('Actualizar Datos'),
                  onTap: () async {
                    final categoryProvider = context.read<CategoryProvider>();
                    final transactionProvider = context
                        .read<TransactionProvider>();
                    await categoryProvider.loadCategories();
                    await transactionProvider.loadTransactions();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Datos actualizados')),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text(
                    'Eliminar Todos los Datos',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () => _showDeleteAllDialog(context),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Acerca de',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const ListTile(
              leading: Icon(Icons.info),
              title: Text('Mi Presupuesto'),
              subtitle: Text(
                'Versión .1.0\nAplicación de control de finanzas personales\nPowered by Edward Ceballos',
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Todos los Datos'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar todos los datos? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              // Aquí podrías implementar la lógica para eliminar todos los datos
              // Por ahora solo cerramos el diálogo
              Navigator.pop(context);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Función en desarrollo')),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  static Widget _buildInstructionStep({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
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
    );
  }
}
