# HistoryKit 架构设计

本文档描述 HistoryKit 项目的架构设计原则和实现方案。

## 目录

1. [设计原则](#设计原则)
2. [目录结构](#目录结构)
3. [模块划分](#模块划分)
4. [数据流](#数据流)
5. [持久化策略](#持久化策略)
6. [扩展指南](#扩展指南)

## 设计原则

### 1. 简单性原则 (Simplicity)

HistoryKit 提供简单直观的 API，易于理解和使用。

**优势:**
- 快速上手
- 减少学习成本
- 降低出错概率

### 2. 单一职责原则 (Single Responsibility Principle)

每个类只负责一个明确的功能。

**示例:**
- `HistoryItem` 只负责数据模型
- `HistoryService` 只负责业务逻辑
- `HistoryList` 只负责 UI 展示

### 3. 依赖倒置原则 (Dependency Inversion Principle)

高层模块不依赖低层模块，都依赖抽象。

**实现:**
- UI 组件依赖 HistoryService 接口
- 持久化层可以替换实现

### 4. 开闭原则 (Open-Closed Principle)

对扩展开放，对修改关闭。

**实现:**
- 通过 metadata 扩展数据
- 通过自定义 builder 扩展 UI
- 通过继承扩展功能

### 5. 性能优先 (Performance First)

优化常见操作的性能。

**优势:**
- 快速添加和查询
- 高效的持久化
- 流畅的 UI 体验

## 目录结构

```
lib/
├── history_kit.dart              # 主导出文件
└── src/                          # 源代码目录
    ├── models/                   # 数据模型
    │   └── history_item.dart     # 历史项模型
    ├── services/                 # 服务层
    │   └── history_service.dart  # 历史服务
    └── widgets/                  # UI 组件
        ├── history_list.dart     # 列表组件
        └── history_item_widget.dart # 项组件

test/                             # 测试目录
├── history_item_test.dart        # 模型测试
├── history_service_test.dart     # 服务测试
└── history_list_test.dart        # UI 测试

example/                          # 示例应用
└── lib/
    └── main.dart                 # 示例代码
```

## 模块划分

### Models（数据模型）

定义数据结构和序列化逻辑。

#### HistoryItem

**职责:**
- 表示单个历史记录
- JSON 序列化/反序列化
- 时间格式化

**特点:**
- 不可变对象
- 自动生成 ID
- 支持元数据扩展

**示例:**
```dart
final item = HistoryItem(
  title: 'Calculation',
  subtitle: '2 + 2 = 4',
  metadata: {'type': 'basic'},
);
```

### Services（服务层）

实现业务逻辑和数据管理。

#### HistoryService

**职责:**
- 管理历史记录列表
- 提供增删改查接口
- 处理持久化
- 实现搜索和过滤

**特点:**
- 单例模式（可选）
- 自动持久化
- 内存缓存
- 限制最大数量

**示例:**
```dart
final service = HistoryService(
  storageKey: 'app_history',
  maxItems: 100,
);
await service.load();
await service.add(item);
```

### Widgets（UI 组件）

提供可复用的 UI 组件。

#### HistoryList

**职责:**
- 显示历史记录列表
- 处理用户交互
- 支持自定义样式

**特点:**
- 高度可定制
- 支持滑动删除
- 支持下拉刷新
- 空状态处理

#### HistoryItemWidget

**职责:**
- 显示单个历史项
- 支持自定义布局

**特点:**
- 灵活的布局
- 可自定义样式
- 支持前置/后置 Widget

## 数据流

### 添加历史记录

```
用户操作
    ↓
调用 service.add()
    ↓
添加到内存列表
    ↓
保存到本地存储
    ↓
通知 UI 更新
```

### 加载历史记录

```
应用启动
    ↓
调用 service.load()
    ↓
从本地存储读取
    ↓
反序列化为对象
    ↓
更新内存列表
    ↓
通知 UI 更新
```

### 搜索历史记录

```
用户输入关键词
    ↓
调用 service.search()
    ↓
遍历内存列表
    ↓
匹配标题和副标题
    ↓
返回结果列表
```

## 持久化策略

### 存储方案

使用 SharedPreferences 存储 JSON 数据。

**优势:**
- 跨平台支持
- 简单易用
- 自动同步

**限制:**
- 适合小到中等数据量
- 不适合大量数据

### 数据格式

```json
{
  "items": [
    {
      "id": "uuid-1",
      "title": "Calculation",
      "subtitle": "2 + 2 = 4",
      "timestamp": "2026-03-06T10:00:00.000",
      "metadata": {"type": "basic"}
    }
  ]
}
```

### 保存时机

- 添加项时自动保存
- 删除项时自动保存
- 清空时自动保存

### 性能优化

1. **批量操作**: 使用 `addAll()` 减少保存次数
2. **延迟保存**: 可选的延迟保存策略
3. **增量更新**: 只保存变更的数据

## 扩展指南

### 添加自定义字段

通过 metadata 添加自定义数据：

```dart
final item = HistoryItem(
  title: 'Calculation',
  subtitle: '2 + 2 = 4',
  metadata: {
    'type': 'scientific',
    'mode': 'radians',
    'result': 4.0,
    'tags': ['math', 'basic'],
  },
);

// 访问自定义字段
final type = item.metadata?['type'];
final tags = item.metadata?['tags'] as List?;
```

### 自定义 UI

使用自定义 builder：

```dart
HistoryList(
  service: service,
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

### 扩展 HistoryService

继承 HistoryService 添加自定义功能：

```dart
class TaggedHistoryService extends HistoryService {
  TaggedHistoryService({
    required super.storageKey,
    super.maxItems,
  });

  // 添加标签过滤
  List<HistoryItem> filterByTag(String tag) {
    return items.where((item) {
      final tags = item.metadata?['tags'] as List?;
      return tags?.contains(tag) ?? false;
    }).toList();
  }

  // 添加标签管理
  Future<void> addTag(String itemId, String tag) async {
    final index = items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      final item = items[index];
      final tags = (item.metadata?['tags'] as List?)?.cast<String>() ?? [];
      if (!tags.contains(tag)) {
        tags.add(tag);
        final newItem = HistoryItem(
          id: item.id,
          title: item.title,
          subtitle: item.subtitle,
          timestamp: item.timestamp,
          metadata: {...?item.metadata, 'tags': tags},
        );
        items[index] = newItem;
        await _save();
      }
    }
  }
}
```

### 自定义持久化

实现自定义存储后端：

```dart
abstract class HistoryStorage {
  Future<void> save(List<HistoryItem> items);
  Future<List<HistoryItem>> load();
  Future<void> clear();
}

class FileHistoryStorage implements HistoryStorage {
  final String filePath;

  FileHistoryStorage(this.filePath);

  @override
  Future<void> save(List<HistoryItem> items) async {
    final file = File(filePath);
    final json = jsonEncode({
      'items': items.map((item) => item.toJson()).toList(),
    });
    await file.writeAsString(json);
  }

  @override
  Future<List<HistoryItem>> load() async {
    final file = File(filePath);
    if (!await file.exists()) return [];
    
    final json = await file.readAsString();
    final data = jsonDecode(json) as Map<String, dynamic>;
    final items = (data['items'] as List)
        .map((item) => HistoryItem.fromJson(item))
        .toList();
    return items;
  }

  @override
  Future<void> clear() async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
```

## 设计模式

### 仓储模式 (Repository Pattern)

HistoryService 作为仓储层：

- 封装数据访问逻辑
- 提供统一的接口
- 隐藏持久化细节

### 观察者模式 (Observer Pattern)

使用 Flutter 的状态管理：

- ChangeNotifier 通知 UI 更新
- StreamController 发送事件

### 工厂模式 (Factory Pattern)

HistoryItem.fromJson 工厂方法：

- 从 JSON 创建对象
- 处理数据转换

## 性能优化

### 1. 内存管理

限制最大项目数：

```dart
final service = HistoryService(
  storageKey: 'history',
  maxItems: 100, // 最多保存 100 项
);
```

### 2. 搜索优化

使用索引加速搜索：

```dart
class IndexedHistoryService extends HistoryService {
  final Map<String, List<HistoryItem>> _titleIndex = {};

  @override
  Future<void> add(HistoryItem item) async {
    await super.add(item);
    _updateIndex(item);
  }

  void _updateIndex(HistoryItem item) {
    final words = item.title.toLowerCase().split(' ');
    for (final word in words) {
      _titleIndex.putIfAbsent(word, () => []).add(item);
    }
  }

  @override
  List<HistoryItem> search(String query) {
    final word = query.toLowerCase();
    return _titleIndex[word] ?? [];
  }
}
```

### 3. 延迟加载

按需加载历史记录：

```dart
class LazyHistoryService extends HistoryService {
  int _loadedCount = 0;
  static const _pageSize = 20;

  List<HistoryItem> loadMore() {
    final start = _loadedCount;
    final end = min(_loadedCount + _pageSize, items.length);
    _loadedCount = end;
    return items.sublist(start, end);
  }
}
```

## 最佳实践

### 1. 使用 async/await

```dart
// ✅ 好的做法
Future<void> addHistory() async {
  await service.add(item);
  print('Added');
}

// ❌ 不好的做法
void addHistory() {
  service.add(item).then((_) {
    print('Added');
  });
}
```

### 2. 错误处理

```dart
// ✅ 好的做法
try {
  await service.load();
} catch (e) {
  print('Failed to load history: $e');
  // 显示错误提示
}

// ❌ 不好的做法
await service.load(); // 可能抛出异常
```

### 3. 资源清理

```dart
class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late HistoryService _service;

  @override
  void initState() {
    super.initState();
    _service = HistoryService(storageKey: 'history');
    _service.load();
  }

  @override
  void dispose() {
    // 清理资源
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HistoryList(service: _service);
  }
}
```

## 总结

HistoryKit 的架构设计遵循 SOLID 原则和常见设计模式，通过模块化、可扩展的设计，实现了：

1. **简单易用**：直观的 API 设计
2. **高性能**：优化的数据结构和算法
3. **易扩展**：支持自定义和扩展
4. **易测试**：模块独立，测试简单
5. **跨平台**：支持所有 Flutter 平台

这种设计为项目的长期发展和维护奠定了坚实的基础。

---

**文档版本**: 1.0  
**创建日期**: 2026-03-06  
**作者**: ZenKitX Team
