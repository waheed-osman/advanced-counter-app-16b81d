import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_counter_app/models/counter_item.dart';

void main() {
  group('CounterItem Model Tests', () {
    test('Initial properties and progress calculation', () {
      final item = CounterItem(
        id: '1',
        name: 'test',
        value: 10,
        target: 20,
        colorValue: Colors.blue.value,
        updatedAt: DateTime.now(),
      );

      expect(item.value, 10);
      expect(item.target, 20);
      expect(item.progress, 0.5);
      expect(item.isCompleted, false);
    });

    test('Completion check when value reaches target', () {
      final item = CounterItem(
        id: '2',
        name: 'completed test',
        target: 33,
        value: 33,
        colorValue: Colors.green.value,
        updatedAt: DateTime.now(),
      );

      expect(item.isCompleted, true);
      expect(item.progress, 1.0);
    });

    test('JSON serialization roundtrip', () {
      final now = DateTime.now();
      final item = CounterItem(
        id: '3',
        name: 'json test',
        value: 5,
        target: 10,
        colorValue: Colors.red.value,
        updatedAt: now,
        isPinned: true,
        totalClicks: 15,
      );

      final json = item.toJson();
      final restored = CounterItem.fromJson(json);

      expect(restored.id, item.id);
      expect(restored.name, item.name);
      expect(restored.value, item.value);
      expect(restored.target, item.target);
      expect(restored.colorValue, item.colorValue);
      expect(restored.isPinned, item.isPinned);
      expect(restored.totalClicks, item.totalClicks);
    });
  });
}
