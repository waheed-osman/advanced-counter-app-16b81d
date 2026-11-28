import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/counter_item.dart';
import '../providers/counter_provider.dart';

class AddEditCounterScreen extends StatefulWidget {
  final CounterItem? counterToEdit;

  const AddEditCounterScreen({super.key, this.counterToEdit});

  @override
  State<AddEditCounterScreen> createState() => _AddEditCounterScreenState();
}

class _AddEditCounterScreenState extends State<AddEditCounterScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late int _value;
  late int _target;
  late int _colorValue;

  final List<Color> _availableColors = [
    Colors.indigo,
    Colors.blue,
    Colors.teal,
    Colors.green,
    Colors.orange,
    Colors.deepOrange,
    Colors.red,
    Colors.purple,
    Colors.pink,
    Colors.blueGrey,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.counterToEdit != null) {
      _name = widget.counterToEdit!.name;
      _value = widget.counterToEdit!.value;
      _target = widget.counterToEdit!.target;
      _colorValue = widget.counterToEdit!.colorValue;
    } else {
      _name = '';
      _value = 0;
      _target = 33;
      _colorValue = Colors.indigo.value;
    }
  }

  void _saveForm() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();
      final provider = Provider.of<CounterProvider>(context, listen: false);

      if (widget.counterToEdit == null) {
        final newItem = CounterItem(
          id: const Uuid().v4(),
          name: _name.trim(),
          value: _value,
          target: _target,
          colorValue: _colorValue,
          updatedAt: DateTime.now(),
        );
        provider.addCounter(newItem);
      } else {
        final updated = widget.counterToEdit!.copyWith(
          name: _name.trim(),
          value: _value,
          target: _target,
          colorValue: _colorValue,
          updatedAt: DateTime.now(),
        );
        provider.updateCounter(updated);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.counterToEdit != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل العداد' : 'إضافة عداد جديد'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveForm,
            tooltip: 'حفظ',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(
                  labelText: 'اسم العداد (مثل: سبحان الله، المهام)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'الرجاء إدخال اسم العداد';
                  }
                  return null;
                },
                onSaved: (val) => _name = val ?? '',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _value.toString(),
                      decoration: const InputDecoration(
                        labelText: 'القيمة الابتدائية',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.play_arrow),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        final num = int.tryParse(val ?? '');
                        if (num == null || num < 0) {
                          return 'قيمة غير صالحة';
                        }
                        return null;
                      },
                      onSaved: (val) => _value = int.parse(val ?? '0'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: _target.toString(),
                      decoration: const InputDecoration(
                        labelText: 'الهدف (0 بدون هدف)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.flag),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        final num = int.tryParse(val ?? '');
                        if (num == null || num < 0) {
                          return 'قيمة غير صالحة';
                        }
                        return null;
                      },
                      onSaved: (val) => _target = int.parse(val ?? '0'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'اختر لون العداد',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _availableColors.map((color) {
                  final isSelected = _colorValue == color.value;
                  return GestureDetector(
                    onTap: () => setState(() => _colorValue = color.value),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            .toString() == 'true' // trick to avoid unused warnings
                            ? Border.all(
                                color: theme.colorScheme.onSurface,
                                width: 3,
                              )
                            : null,
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                        ],
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saveForm,
                  icon: const Icon(Icons.save),
                  label: Text(isEditing ? 'حفظ التعديلات' : 'إضافة العداد'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
