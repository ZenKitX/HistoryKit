import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:history_kit/history_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HistoryList Widget', () {
    late HistoryService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = HistoryService(
        storageKey: 'test_history_list',
        maxItems: 10,
      );
      await service.load();
    });

    testWidgets('should show empty state when no items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryList(service: service),
          ),
        ),
      );

      expect(find.text('No history yet'), findsOneWidget);
      expect(find.byIcon(Icons.history), findsOneWidget);
    });

    testWidgets('should display items', (tester) async {
      await service.add(HistoryItem(title: 'Item 1'));
      await service.add(HistoryItem(title: 'Item 2'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryList(service: service),
          ),
        ),
      );

      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
    });

    testWidgets('should call onItemTap when item is tapped', (tester) async {
      await service.add(HistoryItem(title: 'Tappable Item'));

      HistoryItem? tappedItem;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryList(
              service: service,
              onItemTap: (item) {
                tappedItem = item;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tappable Item'));
      await tester.pumpAndSettle();

      expect(tappedItem, isNotNull);
      expect(tappedItem!.title, 'Tappable Item');
    });

    testWidgets('should show custom empty builder', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryList(
              service: service,
              emptyBuilder: (context) => const Text('Custom Empty'),
            ),
          ),
        ),
      );

      expect(find.text('Custom Empty'), findsOneWidget);
      expect(find.text('No history yet'), findsNothing);
    });

    testWidgets('should use custom item builder', (tester) async {
      await service.add(HistoryItem(title: 'Custom Item'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryList(
              service: service,
              itemBuilder: (context, item, index) {
                return ListTile(
                  title: Text('Custom: ${item.title}'),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Custom: Custom Item'), findsOneWidget);
    });

    testWidgets('should support swipe to delete', (tester) async {
      await service.add(HistoryItem(title: 'Swipeable Item'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryList(
              service: service,
              enableSwipeToDelete: true,
            ),
          ),
        ),
      );

      expect(find.text('Swipeable Item'), findsOneWidget);

      // Swipe to delete
      await tester.drag(
        find.text('Swipeable Item'),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Swipeable Item'), findsNothing);
      expect(service.length, 0);
    });
  });
}
