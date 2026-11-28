import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';
import '../models/counter_item.dart';
import '../services/storage_service.dart';

class CounterProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();

  List<CounterItem> _counters = [];
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool? _isDarkMode;
  bool _isLoading = true;

  List<CounterItem> get counters {
    final sorted = List<CounterItem>.from(_counters);
    sorted.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return sorted;
  }

  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  bool? get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;

  CounterProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _counters = await _storageService.loadCounters();
    _soundEnabled = await _storageService.loadSoundEnabled();
    _vibrationEnabled = await _storageService.loadVibrationEnabled();
    _isDarkMode = await _storageService.loadDarkMode();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _save() async {
    await _storageService.saveCounters(_counters);
    notifyListeners();
  }

  Future<void> _triggerFeedback() async {
    if (_vibrationEnabled) {
      try {
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(duration: 40);
        }
      } catch (_) {}
    }
  }

  Future<void> addCounter(CounterItem item) async {
    _counters.add(item);
    await _save();
  }

  Future<void> updateCounter(CounterItem updated) async {
    final index = _counters.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      _counters[index] = updated;
      await _save();
    }
  }

  Future<void> deleteCounter(String id) async {
    _counters.removeWhere((c) => c.id == id);
    await _save();
  }

  Future<void> increment(String id) async {
    final index = _counters.indexWhere((c) => c.id == id);
    if (index != -1) {
      final item = _counters[index];
      _counters[index] = item.copyWith(
        value: item.value + 1,
        totalClicks: item.totalClicks + 1,
        updatedAt: DateTime.now(),
      );
      await _triggerFeedback();
      await _save();
    }
  }

  Future<void> decrement(String id) async {
    final index = _counters.indexWhere((c) => c.id == id);
    if (index != -1) {
      final item = _counters[index];
      if (item.value > 0) {
        _counters[index] = item.copyWith(
          value: item.value - 1,
          updatedAt: DateTime.now(),
        );
        await _triggerFeedback();
        await _save();
      }
    }
  }

  Future<void> resetCounter(String id) async {
    final index = _counters.indexWhere((c) => c.id == id);
    if (index != -1) {
      final item = _counters[index];
      _counters[index] = item.copyWith(
        value: 0,
        updatedAt: DateTime.now(),
      );
      await _save();
    }
  }

  Future<void> togglePin(String id) async {
    final index = _counters.indexWhere((c) => c.id == id);
    if (index != -1) {
      final item = _counters[index];
      _counters[index] = item.copyWith(
        isPinned: !item.isPinned,
        updatedAt: DateTime.now(),
      );
      await _save();
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    await _storageService.saveSoundEnabled(enabled);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    _vibrationEnabled = enabled;
    await _storageService.saveVibrationEnabled(enabled);
    notifyListeners();
  }

  Future<void> setDarkMode(bool? isDark) async {
    _isDarkMode = isDark;
    await _storageService.saveDarkMode(isDark);
    notifyListeners();
  }
}
