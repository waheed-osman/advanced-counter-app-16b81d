import 'package:flutter/material.dart';

class CounterItem {
  final String id;
  String name;
  int value;
  int target;
  int colorValue;
  DateTime updatedAt;
  bool isPinned;
  int totalClicks;

  CounterItem({
    required this.id,
    required this.name,
    required this.value,
    required this.target,
    required this.colorValue,
    required this.updatedAt,
    this.isPinned = false,
    this.totalClicks = 0,
  });

  Color get color => Color(colorValue);

  double get progress {
    if (target <= 0) return 0.0;
    final p = value / target;
    return p > 1.0 ? 1.0 : p;
  }

  bool get isCompleted => target > 0 && value >= target;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'value': value,
        'target': target,
        'colorValue': colorValue,
        'updatedAt': updatedAt.toIso8601String(),
        'isPinned': isPinned,
        'totalClicks': totalClicks,
      };

  factory CounterItem.fromJson(Map<String, dynamic> json) => CounterItem(
        id: json['id'] as String,
        name: json['name'] as String,
        value: json['value'] as int,
        target: json['target'] as int,
        colorValue: json['colorValue'] as int,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        isPinned: json['isPinned'] as bool? ?? false,
        totalClicks: json['totalClicks'] as int? ?? 0,
      );

  CounterItem copyWith({
    String? name,
    int? value,
    int? target,
    int? colorValue,
    DateTime? updatedAt,
    bool? isPinned,
    int? totalClicks,
  }) {
    return CounterItem(
      id: id,
      name: name ?? this.name,
      value: value ?? this.value,
      target: target ?? this.target,
      colorValue: colorValue ?? this.colorValue,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      totalClicks: totalClicks ?? this.totalClicks,
    );
  }
}
