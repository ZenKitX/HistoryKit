import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';

/// Service for managing history items with local persistence
class HistoryService {
  /// Create a history service with custom storage key and max items
  HistoryService({
    required this.storageKey,
    this.maxItems = 100,
  });

  final String storageKey;
  final int maxItems;

  List<HistoryItem> _items = [];

  /// Get all history items (read-only)
  List<HistoryItem> get items => List.unmodifiable(_items);

  /// Get number of items
  int get length => _items.length;

  /// Check if history is empty
  bool get isEmpty => _items.isEmpty;

  /// Check if history is not empty
  bool get isNotEmpty => _items.isNotEmpty;

  /// Add a new history item
  Future<void> add(HistoryItem item) async {
    // Add to beginning of list
    _items.insert(0, item);

    // Limit number of items
    if (_items.length > maxItems) {
      _items = _items.sublist(0, maxItems);
    }

    await _save();
  }

  /// Add multiple items at once
  Future<void> addAll(List<HistoryItem> items) async {
    for (var item in items) {
      _items.insert(0, item);
    }

    // Limit number of items
    if (_items.length > maxItems) {
      _items = _items.sublist(0, maxItems);
    }

    await _save();
  }

  /// Remove item at index
  Future<void> removeAt(int index) async {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      await _save();
    }
  }

  /// Remove item by id
  Future<bool> removeById(String id) async {
    final initialLength = _items.length;
    _items.removeWhere((item) => item.id == id);

    if (_items.length < initialLength) {
      await _save();
      return true;
    }
    return false;
  }

  /// Clear all history
  Future<void> clear() async {
    _items.clear();
    await _save();
  }

  /// Load history from local storage
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? json = prefs.getString(storageKey);

      if (json != null) {
        final List<dynamic> decoded = jsonDecode(json);
        _items = decoded.map((item) => HistoryItem.fromJson(item)).toList();
      }
    } catch (e) {
      // If loading fails, use empty list
      _items = [];
    }
  }

  /// Save history to local storage
  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> json =
          _items.map((item) => item.toJson()).toList();
      await prefs.setString(storageKey, jsonEncode(json));
    } catch (e) {
      // Silent failure
    }
  }

  /// Search items by title or subtitle
  List<HistoryItem> search(String query) {
    if (query.isEmpty) return items;

    final lowerQuery = query.toLowerCase();
    return _items.where((item) {
      final titleMatch = item.title.toLowerCase().contains(lowerQuery);
      final subtitleMatch =
          item.subtitle?.toLowerCase().contains(lowerQuery) ?? false;
      return titleMatch || subtitleMatch;
    }).toList();
  }

  /// Filter items by date range
  List<HistoryItem> filterByDateRange(DateTime start, DateTime end) {
    return _items.where((item) {
      return item.timestamp.isAfter(start) && item.timestamp.isBefore(end);
    }).toList();
  }

  /// Get items from today
  List<HistoryItem> getToday() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    return filterByDateRange(today, tomorrow);
  }

  /// Get items from this week
  List<HistoryItem> getThisWeek() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return filterByDateRange(weekAgo, now);
  }

  /// Get statistics
  Map<String, int> getStatistics() {
    if (_items.isEmpty) {
      return {
        'total': 0,
        'today': 0,
        'thisWeek': 0,
      };
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = now.subtract(const Duration(days: 7));

    int todayCount = 0;
    int weekCount = 0;

    for (var item in _items) {
      if (item.timestamp.isAfter(today)) {
        todayCount++;
      }
      if (item.timestamp.isAfter(weekAgo)) {
        weekCount++;
      }
    }

    return {
      'total': _items.length,
      'today': todayCount,
      'thisWeek': weekCount,
    };
  }

  /// Export history as JSON string
  String exportAsJson() {
    final List<Map<String, dynamic>> json =
        _items.map((item) => item.toJson()).toList();
    return jsonEncode(json);
  }

  /// Import history from JSON string
  Future<void> importFromJson(String jsonString) async {
    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      final imported =
          decoded.map((item) => HistoryItem.fromJson(item)).toList();

      // Add imported items
      await addAll(imported);
    } catch (e) {
      throw Exception('Failed to import history: $e');
    }
  }
}
