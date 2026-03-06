# HistoryKit API 参考文档

本文档提供 HistoryKit 的完整 API 参考。

## 目录

- [HistoryItem](#historyitem)
- [HistoryService](#historyservice)
- [HistoryList](#historylist)
- [HistoryItemWidget](#historyitemwidget)

---

## HistoryItem

历史记录项模型，表示单个历史记录。

### 构造函数

```dart
HistoryItem({
  String? id,
  required String title,
  String? subtitle,
  DateTime? timestamp,
  Map<String, dynamic>? metadata,
})
```

**参数:**
- `id`: 唯一标识符（可选，自动生成）
- `title`: 主标题（必需）
- `subtitle`: 副标题（可选）
- `timestamp`: 时间戳（可选，默认为当前时间）
- `metadata`: 元数据（可选）

**示例:**
```dart
final item = HistoryItem(
  title: 'Calculation',
  subtitle: '2 + 2 = 4',
  metadata: {'type': 'basic', 'result': 4},
);
```

### 属性

#### id

```dart
String id
```

唯一标识符，自动生成的 UUID。

#### title

```dart
String title
```

主标题文本。

#### subtitle

```dart
String? subtitle
```

副标题文本（可选）。

#### timestamp

```dart
DateTime timestamp
```

创建时间戳。

#### metadata

```dart
Map<String, dynamic>? metadata
```

自定义元数据（可选）。

#### formattedTime

```dart
String get formattedTime
```

格式化的相对时间字符串。

**返回值:**
- "刚刚" - 少于 1 分钟
- "X 分钟前" - 少于 1 小时
- "X 小时前" - 少于 1 天
- "X 天前" - 少于 30 天
- "X 个月前" - 少于 365 天
- "X 年前" - 超过 365 天

**示例:**
```dart
final item = HistoryItem(
  title: 'Test',
  timestamp: DateTime.now().subtract(Duration(hours: 2)),
);
print(item.formattedTime); // "2 小时前"
```

### 方法

#### toJson

```dart
Map<String, dynamic> toJson()
```

将历史项转换为 JSON 对象。

**返回:** JSON 对象

**示例:**
```dart
final json = item.toJson();
// {
//   'id': 'uuid',
//   'title': 'Calculation',
//   'subtitle': '2 + 2 = 4',
//   'timestamp': '2026-03-06T10:00:00.000',
//   'metadata': {'type': 'basic', 'result': 4}
// }
```

#### fromJson

```dart
static HistoryItem fromJson(Map<String, dynamic> json)
```

从 JSON 对象创建历史项。

**参数:**
- `json`: JSON 对象

**返回:** HistoryItem 实例

**示例:**
```dart
final item = HistoryItem.fromJson({
  'id': 'uuid',
  'title': 'Calculation',
  'subtitle': '2 + 2 = 4',
  'timestamp': '2026-03-06T10:00:00.000',
});
```

---

## HistoryService

历史记录服务，管理历史记录的增删改查和持久化。

### 构造函数

```dart
HistoryService({
  required String storageKey,
  int maxItems = 100,
})
```

**参数:**
- `storageKey`: 存储键名（必需）
- `maxItems`: 最大项目数（默认 100）

**示例:**
```dart
final history = HistoryService(
  storageKey: 'my_app_history',
  maxItems: 200,
);
```

### 属性

#### items

```dart
List<HistoryItem> get items
```

所有历史记录项的只读列表。

**示例:**
```dart
final allItems = history.items;
print('Total: ${allItems.length}');
```

### 方法

#### load

```dart
Future<void> load()
```

从本地存储加载历史记录。

**示例:**
```dart
await history.load();
```

#### add

```dart
Future<void> add(HistoryItem item)
```

添加单个历史记录项。

**参数:**
- `item`: 要添加的历史项

**示例:**
```dart
await history.add(HistoryItem(
  title: 'New calculation',
  subtitle: '5 + 3 = 8',
));
```

#### addAll

```dart
Future<void> addAll(List<HistoryItem> items)
```

批量添加历史记录项。

**参数:**
- `items`: 要添加的历史项列表

**示例:**
```dart
await history.addAll([
  HistoryItem(title: 'Item 1'),
  HistoryItem(title: 'Item 2'),
  HistoryItem(title: 'Item 3'),
]);
```

#### removeAt

```dart
Future<void> removeAt(int index)
```

根据索引删除历史项。

**参数:**
- `index`: 要删除的项的索引

**示例:**
```dart
await history.removeAt(0); // 删除第一项
```

#### removeById

```dart
Future<void> removeById(String id)
```

根据 ID 删除历史项。

**参数:**
- `id`: 要删除的项的 ID

**示例:**
```dart
await history.removeById('item-uuid');
```

#### clear

```dart
Future<void> clear()
```

清空所有历史记录。

**示例:**
```dart
await history.clear();
```

#### search

```dart
List<HistoryItem> search(String query)
```

搜索历史记录。

**参数:**
- `query`: 搜索关键词

**返回:** 匹配的历史项列表

**搜索范围:**
- 标题
- 副标题

**示例:**
```dart
final results = history.search('calculation');
print('Found ${results.length} items');
```

#### filterByDateRange

```dart
List<HistoryItem> filterByDateRange(DateTime start, DateTime end)
```

按日期范围过滤历史记录。

**参数:**
- `start`: 开始日期
- `end`: 结束日期

**返回:** 在日期范围内的历史项列表

**示例:**
```dart
final start = DateTime(2026, 3, 1);
final end = DateTime(2026, 3, 31);
final filtered = history.filterByDateRange(start, end);
```

#### getToday

```dart
List<HistoryItem> getToday()
```

获取今天的历史记录。

**返回:** 今天的历史项列表

**示例:**
```dart
final today = history.getToday();
print('Today: ${today.length} items');
```

#### getThisWeek

```dart
List<HistoryItem> getThisWeek()
```

获取本周的历史记录。

**返回:** 本周的历史项列表

**示例:**
```dart
final thisWeek = history.getThisWeek();
print('This week: ${thisWeek.length} items');
```

#### getStatistics

```dart
Map<String, int> getStatistics()
```

获取统计信息。

**返回:** 包含统计数据的 Map

**统计项:**
- `total`: 总数
- `today`: 今天
- `thisWeek`: 本周

**示例:**
```dart
final stats = history.getStatistics();
print('Total: ${stats['total']}');
print('Today: ${stats['today']}');
print('This week: ${stats['thisWeek']}');
```

#### exportAsJson

```dart
String exportAsJson()
```

导出为 JSON 字符串。

**返回:** JSON 字符串

**示例:**
```dart
final json = history.exportAsJson();
// 保存到文件或分享
```

#### importFromJson

```dart
Future<void> importFromJson(String jsonString)
```

从 JSON 字符串导入。

**参数:**
- `jsonString`: JSON 字符串

**示例:**
```dart
await history.importFromJson(jsonString);
```

---

## HistoryList

历史记录列表 Widget，显示历史记录列表。

### 构造函数

```dart
HistoryList({
  Key? key,
  required HistoryService service,
  Function(HistoryItem)? onItemTap,
  Function(HistoryItem)? onItemLongPress,
  Widget Function(BuildContext, HistoryItem, int)? itemBuilder,
  Widget Function(BuildContext)? emptyBuilder,
  Widget Function(BuildContext, int)? separatorBuilder,
  bool enableSwipeToDelete = true,
  bool enablePullToRefresh = false,
  Future<void> Function()? onRefresh,
  bool showTimestamp = true,
})
```

**参数:**
- `service`: HistoryService 实例（必需）
- `onItemTap`: 点击回调
- `onItemLongPress`: 长按回调
- `itemBuilder`: 自定义项构建器
- `emptyBuilder`: 自定义空状态构建器
- `separatorBuilder`: 自定义分隔符构建器
- `enableSwipeToDelete`: 启用滑动删除（默认 true）
- `enablePullToRefresh`: 启用下拉刷新（默认 false）
- `onRefresh`: 刷新回调
- `showTimestamp`: 显示时间戳（默认 true）

**示例:**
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
)
```

---

## HistoryItemWidget

历史记录项 Widget，显示单个历史记录。

### 构造函数

```dart
HistoryItemWidget({
  Key? key,
  required HistoryItem item,
  VoidCallback? onTap,
  VoidCallback? onLongPress,
  Widget? leading,
  Widget? trailing,
  bool showTimestamp = true,
  TextStyle? titleStyle,
  TextStyle? subtitleStyle,
  TextStyle? timestampStyle,
})
```

**参数:**
- `item`: HistoryItem 实例（必需）
- `onTap`: 点击回调
- `onLongPress`: 长按回调
- `leading`: 前置 Widget
- `trailing`: 后置 Widget
- `showTimestamp`: 显示时间戳（默认 true）
- `titleStyle`: 标题样式
- `subtitleStyle`: 副标题样式
- `timestampStyle`: 时间戳样式

**示例:**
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

---

## 使用示例

### 完整示例

```dart
import 'package:flutter/material.dart';
import 'package:history_kit/history_kit.dart';

class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late HistoryService _history;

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
      body: HistoryList(
        service: _history,
        enableSwipeToDelete: true,
        enablePullToRefresh: true,
        onRefresh: _loadHistory,
        onItemTap: (item) {
          // 处理点击
        },
      ),
    );
  }
}
```

---

**文档版本**: 1.0  
**更新日期**: 2026-03-06  
**作者**: ZenKitX Team
