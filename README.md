# HistoryKit

A flexible history management package for Flutter applications with local persistence, search, filtering, and statistics.

## Features

- **Generic History Items**: Flexible model with title, subtitle, timestamp, and metadata
- **Local Persistence**: Automatic saving to SharedPreferences
- **Search & Filter**: Search by text, filter by date range
- **Statistics**: Track usage patterns (today, this week, total)
- **Import/Export**: JSON-based data portability
- **Configurable Limits**: Set maximum number of items to store
- **Type-Safe**: Full Dart type safety with null safety support
- **UI Components**: Ready-to-use widgets (HistoryList, HistoryItemWidget)
- **Swipe to Delete**: Built-in dismissible support
- **Pull to Refresh**: Optional refresh functionality

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  history_kit:
    path: ../packages/HistoryKit
```

## Usage

### Basic Usage

```dart
import 'package:history_kit/history_kit.dart';

// Create a history service
final history = HistoryService(
  storageKey: 'my_app_history',
  maxItems: 100,
);

// Load existing history
await history.load();

// Add items
await history.add(HistoryItem(
  title: 'Calculation',
  subtitle: '2 + 2 = 4',
));

// Get all items
final items = history.items;

// Search
final results = history.search('calculation');

// Clear history
await history.clear();
```

### Using UI Components

```dart
// Display history with built-in list widget
HistoryList(
  service: historyService,
  enableSwipeToDelete: true,
  enablePullToRefresh: true,
  onRefresh: () async {
    await historyService.load();
  },
  onItemTap: (item) {
    print('Tapped: ${item.title}');
  },
  onItemLongPress: (item) {
    // Show details or options
  },
)

// Custom item widget
HistoryItemWidget(
  item: historyItem,
  onTap: () => print('Tapped'),
  showTimestamp: true,
  leading: Icon(Icons.calculate),
  trailing: IconButton(
    icon: Icon(Icons.delete),
    onPressed: () => deleteItem(),
  ),
)
```

### Advanced Features

```dart
// Filter by date range
final today = history.getToday();
final thisWeek = history.getThisWeek();

// Custom date range
final start = DateTime(2024, 1, 1);
final end = DateTime(2024, 12, 31);
final filtered = history.filterByDateRange(start, end);

// Get statistics
final stats = history.getStatistics();
print('Total: ${stats['total']}');
print('Today: ${stats['today']}');
print('This week: ${stats['thisWeek']}');

// Export/Import
final json = history.exportAsJson();
await history.importFromJson(json);

// Remove items
await history.removeAt(0);
await history.removeById('item-id');
```

### Custom History Items

```dart
// Create items with metadata
final item = HistoryItem(
  title: 'Complex Calculation',
  subtitle: 'sin(45) + cos(30)',
  metadata: {
    'type': 'scientific',
    'mode': 'radians',
    'result': 1.577,
  },
);

await history.add(item);

// Access metadata
final type = item.metadata?['type'];
```

### Time Formatting

```dart
final item = HistoryItem(
  title: 'Recent calculation',
  timestamp: DateTime.now().subtract(Duration(hours: 2)),
);

print(item.formattedTime); // "2 hours ago"
```

### HistoryList Widget

| Property | Type | Description |
|----------|------|-------------|
| `service` | `HistoryService` | History service instance (required) |
| `onItemTap` | `Function(HistoryItem)?` | Callback when item is tapped |
| `onItemLongPress` | `Function(HistoryItem)?` | Callback when item is long pressed |
| `itemBuilder` | `Widget Function(...)?` | Custom item builder |
| `emptyBuilder` | `Widget Function(...)?` | Custom empty state builder |
| `separatorBuilder` | `Widget Function(...)?` | Custom separator builder |
| `enableSwipeToDelete` | `bool` | Enable swipe to delete (default: true) |
| `enablePullToRefresh` | `bool` | Enable pull to refresh (default: false) |
| `onRefresh` | `Future<void> Function()?` | Refresh callback |
| `showTimestamp` | `bool` | Show timestamps (default: true) |

### HistoryItemWidget

| Property | Type | Description |
|----------|------|-------------|
| `item` | `HistoryItem` | History item to display (required) |
| `onTap` | `VoidCallback?` | Tap callback |
| `onLongPress` | `VoidCallback?` | Long press callback |
| `leading` | `Widget?` | Leading widget |
| `trailing` | `Widget?` | Trailing widget |
| `showTimestamp` | `bool` | Show timestamp (default: true) |
| `titleStyle` | `TextStyle?` | Custom title style |
| `subtitleStyle` | `TextStyle?` | Custom subtitle style |
| `timestampStyle` | `TextStyle?` | Custom timestamp style |

## API Reference

### HistoryItem

| Property | Type | Description |
|----------|------|-------------|
| `id` | `String` | Unique identifier (auto-generated) |
| `title` | `String` | Main text |
| `subtitle` | `String?` | Optional secondary text |
| `timestamp` | `DateTime` | When item was created |
| `metadata` | `Map<String, dynamic>?` | Optional custom data |
| `formattedTime` | `String` | Relative time string |

### HistoryService

| Method | Description |
|--------|-------------|
| `add(item)` | Add single item |
| `addAll(items)` | Add multiple items |
| `removeAt(index)` | Remove by index |
| `removeById(id)` | Remove by ID |
| `clear()` | Remove all items |
| `load()` | Load from storage |
| `search(query)` | Search by text |
| `filterByDateRange(start, end)` | Filter by dates |
| `getToday()` | Get today's items |
| `getThisWeek()` | Get this week's items |
| `getStatistics()` | Get usage stats |
| `exportAsJson()` | Export as JSON |
| `importFromJson(json)` | Import from JSON |

## Example

See the [example](example/) directory for a complete sample application.

## Platform Support

- iOS
- Android
- Web
- macOS
- Windows
- Linux

## Dependencies

- `shared_preferences: ^2.2.0` - For local storage

## License

MIT License - see LICENSE file for details

## Contributing

Contributions are welcome! Please read the contributing guidelines before submitting PRs.

## Authors

See AUTHORS file for the list of contributors.
