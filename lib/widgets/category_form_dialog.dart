import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/category_provider.dart';

class CategoryFormDialog extends StatefulWidget {
  final Category? category;
  final String? defaultType;

  const CategoryFormDialog({super.key, this.category, this.defaultType});

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedType;
  Color _selectedColor = Colors.blue;

  final List<Color> _colorOptions = [
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      final c = widget.category!;
      _nameController.text = c.name;
      _selectedType = c.type;
      _selectedColor = Color(c.color);
    } else {
      _selectedType = widget.defaultType ?? 'gasto';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.category == null ? 'Nueva Categoría' : 'Editar Categoría',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nombre
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Tipo
              const Text(
                'Tipo:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              RadioGroup<String?>(
                groupValue: _selectedType,
                onChanged: (value) => setState(() => _selectedType = value),
                child: Column(
                  children: [
                    RadioMenuButton<String>(
                      value: 'ingreso',
                      groupValue: _selectedType,
                      onChanged: (value) =>
                          setState(() => _selectedType = value),
                      child: const Text('Ingreso'),
                    ),
                    RadioMenuButton<String>(
                      value: 'gasto',
                      groupValue: _selectedType,
                      onChanged: (value) =>
                          setState(() => _selectedType = value),
                      child: const Text('Gasto'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Color
              const Text(
                'Color:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _colorOptions.map((color) {
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedColor == color
                              ? Colors.black
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: _selectedColor == color
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => _saveCategory(context.read<CategoryProvider>()),
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  void _saveCategory(CategoryProvider provider) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedType == null) return;

    final category = Category(
      id: widget.category?.id,
      name: _nameController.text,
      type: _selectedType!,
      color: _selectedColor.toARGB32(),
    );

    try {
      if (widget.category == null) {
        await provider.addCategory(category);
      } else {
        await provider.updateCategory(category);
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
