import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../models/counter_item.dart';
import '../providers/counter_provider.dart';
import 'add_edit_counter_screen.dart';

class CounterDetailScreen extends StatelessWidget {
  final String counterId;

  const CounterDetailScreen({super.key, required this.counterId});

  void _confirmReset(BuildContext context, CounterProvider provider, CounterItem counter) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة تعيين العداد'),
        content: Text('هل أنت متأكد من إعادة تعيين عداد "${counter.name}" إلى الصفر؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              provider.resetCounter(counter.id);
              Navigator.pop(ctx);
            },
            child: const Text('إعادة تعيين'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, CounterProvider provider, CounterItem counter) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف العداد'),
        content: Text('هل أنت متأكد من حذف عداد "${counter.name}" نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              provider.deleteCounter(counter.id);
              Navigator.pop(ctx); // close dialog
              Navigator.pop(context); // return to home
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CounterProvider>(context);
    final theme = Theme.of(context);

    CounterItem? counter;
    try {
      counter = provider.counters.firstWhere((c) => c.id == counterId);
    } catch (_) {
      counter = null;
    }

    if (counter == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('العداد غير موجود')),
        body: const Center(
          child: Text('عذراً، هذا العداد غير موجود أو تم حذفه.'),
        ),
      );
    }

    final isCompleted = counter.isCompleted;

    return Scaffold(
      appBar: AppBar(
        title: Text(counter.name),
        actions: [
          IconButton(
            icon: Icon(
              counter.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              color: counter.isPinned ? theme.colorScheme.primary : null,
            ),
            onPressed: () => provider.togglePin(counter.id),
            tooltip: counter.isPinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditCounterScreen(counterToEdit: counter),
                ),
              );
            },
            tooltip: 'تعديل',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, provider, counter!),
            tooltip: 'حذف',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              if (counter.target > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الهدف: ${counter.target}',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      '${(counter.progress * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: counter.progress,
                    minHeight: 10,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCompleted ? Colors.green : counter.color,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        'مبروك! لقد وصلت إلى الهدف المطلوب',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              // Big Counter Display & Decrement
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    iconSize: 36,
                    color: counter.value > 0 ? theme.colorScheme.error : theme.disabledColor,
                    onPressed: counter.value > 0
                        ? () => provider.decrement(counter!.id)
                        : null,
                    tooltip: 'نقصان',
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () => provider.increment(counter!.id),
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: counter.color.withValues(alpha: 0.15),
                        border: Border.all(color: counter.color, width: 4),
                      ),
                      child: Center(
                        child: Text(
                          '${counter.value}',
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: counter.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  // Placeholder for symmetry or quick action
                  const SizedBox(width: 36),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'اضغط على الدائرة للزيادة (+1)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              // Big Increment Button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => provider.increment(counter!.id),
                  icon: const Icon(Icons.add, size: 32),
                  label: const Text('زيادة', style: TextStyle(fontSize: 20)),
                  style: FilledButton.styleFrom(
                    backgroundColor: counter.color,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmReset(context, provider, counter!),
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة تعيين'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    'إجمالي النقرات: ${counter.totalClicks}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    'آخر تعديل: ${intl.DateFormat('HH:mm:ss').format(counter.updatedAt)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
