# HistoryKit Quick Reference

## Installation

```yaml
dependencies:
  history_kit: ^0.1.0
```

## Import

```dart
import 'package:history_kit/history_kit.dart';
```

## Basic Usage

### Create Service

```dart
final history = HistoryService(
  storageKey: 'my_app_history',
  maxItems: 100,
);
```

### Load History

```dart
await history.load();
```

### Add Items

```dart
// Single item
await history.add(HistoryItem(
  title: 'Calculation',
  subtitle: '2 + 2 = 4',
));

// Multiple items
await history.addAll([
  HistoryItem(title: 'Item 1'),
  HistoryItem(title: 'Item 2'),
]);
```

### Get Items

```dart
final items = history.items;
print('Total: ${items.length}');
```

### Search

```dart
final results = history.search('calculation');
print('Found: ${results.length}');
```

### Filter by Date

```dart
// Today
final today = history.getToday();

// This week
final thisWeek = history.getThisWeek();

// Custom range
final start = DateTime(2026, 3, 1);
final end = DateTime(2026, 3, 31);
final filtered = history.filterByDateRange(start, end);
```

### Remove Items

```dart
// By index
await history.removeAt(0);

// By ID
await history.removeById('item-id');

// Clear all
await history.clear();
```

### Statistics

```dart
final stats = history.getStatistics();
print('Total: ${stats['total']}');
print('Today: ${stats['today']}');
print('This week: ${stats['thisWeek']}');
```

### Import/Export

```dart
// Export
final json = history.exportAsJson();

// Import
await history.importFromJson(json);
```

## HistoryItem

### Create Item

```dart
final item = HistoryItem(
  title: 'Calculation',
  subtitle: '2 + 2 = 4',
  metadata: {
    'type': 'basic',
    'result': 4,
  },
);
```

### Access Properties

```dart
print(item.id);           // UUID
print(item.title);        // 'Calculation'
print(item.subtitle);     // '2 + 2 = 4'
print(item.timestamp);    // DateTime
print(item.formattedTime); // '2 hours ago'
print(item.metadata);     // Map
```

### Time Formatting

```dart
final item = HistoryItem(
  title: 'Test',
  timestamp: DateTime.now().subtract(Duration(hours: 2)),
);

print(item.formattedTime); // '2 小时前'
```

Time format examples:
- "刚刚" - < 1 minute
- "5 分钟前" - < 1 hour
- "2 小时前" - < 1 day
- "3 天前" - < 30 days
- "2 个月前" - < 365 days
- "1 年前" - >= 365 days

## UI Components

### HistoryList

```dart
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
    // Show options
  },
)
```

### Custom Item Builder

```dart
HistoryList(
  service: historyService,
  itemBuilder: (context, item, index) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.calculate),
        title: Text(item.title),
        subtitle: Text(item.subtitle ?? ''),
        trailing: Text(item.formattedTime),
      ),
    );
  },
)
```

### Custom Empty State

```dart
HistoryList(
  service: historyService,
  emptyBuilder: (context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64),
          SizedBox(height: 16),
          Text('No history yet'),
        ],
      ),
    );
  },
)
```

### HistoryItemWidget

```dart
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

## Common Patterns

### With Metadata

```dart
// Add with metadata
await history.add(HistoryItem(
  title: 'Scientific Calculation',
  subtitle: 'sin(45) + cos(30)',
  metadata: {
    'type': 'scientific',
    'mode': 'radians',
    'result': 1.577,
    'tags': ['math', 'trigonometry'],
  },
));

// Access metadata
final type = item.metadata?['type'];
final tags = item.metadata?['tags'] as List?;
```

### Search with Filters

```dart
// Search and filter
final results = history
    .search('calculation')
    .where((item) {
      final type = item.metadata?['type'];
      return type == 'scientific';
    })
    .toList();
```

### Pagination

```dart
class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late HistoryService _history;
  int _page = 0;
  static const _pageSize = 20;

  List<HistoryItem> get _visibleItems {
    final start = _page * _pageSize;
    final end = min(start + _pageSize, _history.items.length);
    return _history.items.sublist(start, end);
  }

  void _loadMore() {
    setState(() {
      _page++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _visibleItems.length + 1,
      itemBuilder: (context, index) {
        if (index == _visibleItems.length) {
          return TextButton(
            onPressed: _loadMore,
            child: Text('Load More'),
          );
        }
        return HistoryItemWidget(item: _visibleItems[index]);
      },
    );
  }
}
```

### Grouped by Date

```dart
Map<String, List<HistoryItem>> groupByDate(List<HistoryItem> items) {
  final groups = <String, List<HistoryItem>>{};
  
  for (final item in items) {
    final date = DateFormat('yyyy-MM-dd').format(item.timestamp);
    groups.putIfAbsent(date, () => []).add(item);
  }
  
  return groups;
}

// Usage
final grouped = groupByDate(history.items);
for (final entry in grouped.entries) {
  print('${entry.key}: ${entry.value.length} items');
}
```

### Statistics Dashboard

```dart
class StatisticsWidget extends StatelessWidget {
  final HistoryService service;

  const StatisticsWidget({required this.service});

  @override
  Widget build(BuildContext context) {
    final stats = service.getStatistics();
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _StatCard(
          label: 'Total',
          value: stats['total']!,
          icon: Icons.history,
        ),
        _StatCard(
          label: 'Today',
          value: stats['today']!,
          icon: Icons.today,
        ),
        _StatCard(
          label: 'This Week',
          value: stats['thisWeek']!,
          icon: Icons.date_range,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32),
            SizedBox(height: 8),
            Text(
              value.toString(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}
```

## Complete Example

```dart
import 'package:flutter/material.dart';
import 'package:history_kit/history_kit.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'History Demo',
      home: HistoryPage(),
    );
  }
}

class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late HistoryService _history;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _history = HistoryService(
      storageKey: 'app_history',
      maxItems: 100,
    );
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    await _history.load();
    setState(() {});
  }

  List<HistoryItem> get _filteredItems {
    if (_searchQuery.isEmpty) {
      return _history.items;
    }
    return _history.search(_searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('History'),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep),
            onPressed: () async {
              await _history.clear();
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: HistoryList(
              service: _history,
              enableSwipeToDelete: true,
              enablePullToRefresh: true,
              onRefresh: _loadHistory,
              onItemTap: (item) {
                // Handle tap
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _history.add(HistoryItem(
            title: 'New Item',
            subtitle: DateTime.now().toString(),
          ));
          setState(() {});
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
```

## Tips

1. **Load on startup**: Always call `load()` when initializing the service
2. **Use metadata**: Store custom data in the metadata field
3. **Limit items**: Set appropriate `maxItems` to manage memory
4. **Search efficiently**: Search is case-insensitive and matches partial text
5. **Batch operations**: Use `addAll()` for better performance
6. **Custom UI**: Use builders for complete customization
7. **Error handling**: Wrap async operations in try-catch blocks

## Platform Support

- ✅ iOS
- ✅ Android
- ✅ Web
- ✅ macOS
- ✅ Windows
- ✅ Linux

## Version History

- **0.1.0** - Initial release with core features

---

**文档版本**: 1.0  
**更新日期**: 2026-03-06  
**作者**: ZenKitX Team
