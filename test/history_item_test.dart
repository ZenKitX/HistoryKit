import 'package:flutter_test/flutter_test.dart';
import 'package:history_kit/history_kit.dart';

void main() {
  group('HistoryItem', () {
    test('should create item with auto-generated id', () {
      final item = HistoryItem(title: 'Test');
      expect(item.id, isNotEmpty);
      expect(item.title, 'Test');
      expect(item.subtitle, isNull);
    });

    test('should create item with custom id', () {
      final item = HistoryItem(id: 'custom-id', title: 'Test');
      expect(item.id, 'custom-id');
    });

    test('should create item with all fields', () {
      final timestamp = DateTime(2024, 1, 1);
      final metadata = {'key': 'value'};

      final item = HistoryItem(
        id: 'test-id',
        title: 'Title',
        subtitle: 'Subtitle',
        timestamp: timestamp,
        metadata: metadata,
      );

      expect(item.id, 'test-id');
      expect(item.title, 'Title');
      expect(item.subtitle, 'Subtitle');
      expect(item.timestamp, timestamp);
      expect(item.metadata, metadata);
    });

    test('should format time correctly', () {
      final now = DateTime.now();

      // Just now
      final item1 = HistoryItem(
        title: 'Test',
        timestamp: now.subtract(const Duration(seconds: 30)),
      );
      expect(item1.formattedTime, 'Just now');

      // Minutes ago
      final item2 = HistoryItem(
        title: 'Test',
        timestamp: now.subtract(const Duration(minutes: 5)),
      );
      expect(item2.formattedTime, contains('min ago'));

      // Hours ago
      final item3 = HistoryItem(
        title: 'Test',
        timestamp: now.subtract(const Duration(hours: 2)),
      );
      expect(item3.formattedTime, contains('hours ago'));
    });

    test('should convert to/from JSON', () {
      final timestamp = DateTime(2024, 1, 1, 12, 0);
      final metadata = {'type': 'test', 'value': 123};

      final item = HistoryItem(
        id: 'test-id',
        title: 'Title',
        subtitle: 'Subtitle',
        timestamp: timestamp,
        metadata: metadata,
      );

      final json = item.toJson();
      final restored = HistoryItem.fromJson(json);

      expect(restored.id, item.id);
      expect(restored.title, item.title);
      expect(restored.subtitle, item.subtitle);
      expect(restored.timestamp, item.timestamp);
      expect(restored.metadata, item.metadata);
    });

    test('should create copy with updated fields', () {
      final item = HistoryItem(
        id: 'original',
        title: 'Original Title',
        subtitle: 'Original Subtitle',
      );

      final copy = item.copyWith(
        title: 'New Title',
      );

      expect(copy.id, item.id);
      expect(copy.title, 'New Title');
      expect(copy.subtitle, item.subtitle);
    });

    test('should compare items by id', () {
      final item1 = HistoryItem(id: 'same-id', title: 'Test 1');
      final item2 = HistoryItem(id: 'same-id', title: 'Test 2');
      final item3 = HistoryItem(id: 'different-id', title: 'Test 3');

      expect(item1, equals(item2));
      expect(item1, isNot(equals(item3)));
    });
  });
}
