import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CounterProvider>(context);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'إعدادات التطبيق',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('الاهتزاز عند الضغط'),
            subtitle: const Text('تفعيل الاهتزاز عند زيادة أو نقصان العداد'),
            value: provider.vibrationEnabled,
            onChanged: (val) => provider.setVibrationEnabled(val),
            secondary: const Icon(Icons.vibration),
          ),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('وضع العرض'),
            subtitle: const Text('اختر المظهر المفضل للتطبيق'),
            trailing: DropdownButton<bool?>(
              value: provider.isDarkMode,
              items: const [
                DropdownMenuItem(value: null, child: Text('النظام')),
                DropdownMenuItem(value: false, child: Text('فاتح')),
                DropdownMenuItem(value: true, child: Text('داكن')),
              ],
              onChanged: (val) => provider.setDarkMode(val),
            ),
            leading: const Icon(Icons.brightness_6),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'تطبيق العداد المتقدم • الإصدار 1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
