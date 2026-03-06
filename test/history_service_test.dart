import 'package:flutter_test/flutter_test.dart';
import 'package:history_kit/history_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HistoryService', () {
    late HistoryService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = HistoryService(
        storageKey: 'test_history',
        maxItems: 10,
      );
      await service.load();
    });

    test('should start empty', () {
      expect(service.isEmpty, true);
      expect(service.length, 0);
    });

    test('should add items', () async {
      final item = HistoryItem(title: 'Test');
      await service.add(item);

      expect(service.length, 1);
      expect(service.items.first.title, 'Test');
    });

    test('should add items to beginning', () async {
      await service.add(HistoryItem(title: 'First'));
      await service.add(HistoryItem(title: 'Second'));

      expect(service.items.first.title, 'Second');
      expect(service.items.last.title, 'First');
    });

    test('should respect max items limit', () async {
      for (int i = 0; i < 15; i++) {
        await service.add(HistoryItem(title: 'Item $i'));
      }

      expect(service.length, 10);
    });

    test('should remove item at index', () async {
      await service.add(HistoryItem(title: 'Item 1'));
      await service.add(HistoryItem(title: 'Item 2'));
      await service.add(HistoryItem(title: 'Item 3'));

      await service.removeAt(1);

      expect(service.length, 2);
      expect(service.items[0].title, 'Item 3');
      expect(service.items[1].title, 'Item 1');
    });

    test('should remove item by id', () async {
      final item1 = HistoryItem(id: 'id-1', title: 'Item 1');
      final item2 = HistoryItem(id: 'id-2', title: 'Item 2');

      await service.add(item1);
      await service.add(item2);

      final removed = await service.removeById('id-1');

      expect(removed, true);
      expect(service.length, 1);
      expect(service.items.first.id, 'id-2');
    });

    test('should clear all items', () async {
      await service.add(HistoryItem(title: 'Item 1'));
      await service.add(HistoryItem(title: 'Item 2'));

      await service.clear();

      expect(service.isEmpty, true);
    });

    test('should search items', () async {
      await service.add(HistoryItem(title: 'Apple', subtitle: 'Fruit'));
      await service.add(HistoryItem(title: 'Banana', subtitle: 'Yellow'));
      await service.add(HistoryItem(title: 'Cherry', subtitle: 'Red'));

      final results = service.search('an');

      expect(results.length, 1);
      expect(results.first.title, 'Banana');
    });

    test('should filter by date range', () async {
      final now = DateTime.now();

      await service.add(HistoryItem(
        title: 'Old',
        timestamp: now.subtract(const Duration(days: 10)),
      ));
      await service.add(HistoryItem(
        title: 'Recent',
        timestamp: now.subtract(const Duration(days: 2)),
      ));

      final start = now.subtract(const Duration(days: 5));
      final end = now;
      final results = service.filterByDateRange(start, end);

      expect(results.length, 1);
      expect(results.first.title, 'Recent');
    });

    test('should get today items', () async {
      final now = DateTime.now();

      await service.add(HistoryItem(
        title: 'Today',
        timestamp: now,
      ));
      await service.add(HistoryItem(
        title: 'Yesterday',
        timestamp: now.subtract(const Duration(days: 1)),
      ));

      final today = service.getToday();

      expect(today.length, 1);
      expect(today.first.title, 'Today');
    });

    test('should get statistics', () async {
      final now = DateTime.now();

      await service.add(HistoryItem(title: 'Today 1', timestamp: now));
      await service.add(HistoryItem(title: 'Today 2', timestamp: now));
      await service.add(HistoryItem(
        title: 'This week',
        timestamp: now.subtract(const Duration(days: 3)),
      ));
      await service.add(HistoryItem(
        title: 'Old',
        timestamp: now.subtract(const Duration(days: 10)),
      ));

      final stats = service.getStatistics();

      expect(stats['total'], 4);
      expect(stats['today'], 2);
      expect(stats['thisWeek'], 3);
    });

    test('should export and import JSON', () async {
      await service.add(HistoryItem(title: 'Item 1'));
      await service.add(HistoryItem(title: 'Item 2'));

      final json = service.exportAsJson();

      await service.clear();
      expect(service.isEmpty, true);

      await service.importFromJson(json);

      expect(service.length, 2);
    });

    test('should persist to storage', () async {
      await service.add(HistoryItem(title: 'Persisted'));

      // Create new service instance
      final newService = HistoryService(
        storageKey: 'test_history',
        maxItems: 10,
      );
      await newService.load();

      expect(newService.length, 1);
      expect(newService.items.first.title, 'Persisted');
    });
  });
}
