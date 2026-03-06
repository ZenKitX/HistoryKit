# HistoryKit 代码风格指南

本文档定义了 HistoryKit 项目的代码风格规范。

## 基本原则

1. **一致性**: 保持代码风格一致
2. **可读性**: 代码应该易于理解
3. **简洁性**: 避免不必要的复杂性
4. **可维护性**: 便于后续维护和扩展

## 命名规范

### 文件命名

- 使用 `snake_case`（小写下划线）
- 文件名应该描述其内容

```dart
// 好的示例
history_service.dart
history_item.dart
history_list.dart

// 不好的示例
HistoryService.dart
historyItem.dart
HistoryList.dart
```

### 类命名

- 使用 `PascalCase`（大驼峰）
- 类名应该是名词或名词短语

```dart
// 好的示例
class HistoryService {}
class HistoryItem {}
class HistoryList {}

// 不好的示例
class historyService {}
class history_item {}
class History {}
```

### 变量和方法命名

- 使用 `camelCase`（小驼峰）
- 变量名应该是名词
- 方法名应该是动词或动词短语
- 布尔变量使用 `is`、`has`、`can` 等前缀

```dart
// 好的示例
final service = HistoryService();
final isLoaded = true;
final hasItems = false;

Future<void> load() {}
List<HistoryItem> search(String query) {}

// 不好的示例
final Service = HistoryService();
final loaded = true;

Future<void> loading() {}
List<HistoryItem> searching(String query) {}
```

### 常量命名

- 使用 `lowerCamelCase`
- 编译时常量使用 `const`

```dart
// 好的示例
const defaultMaxItems = 100;
const storageKeyPrefix = 'history_';

// 不好的示例
const DEFAULT_MAX_ITEMS = 100;
const STORAGE_KEY_PREFIX = 'history_';
```

### 枚举命名

- 枚举类型使用 `PascalCase`
- 枚举值使用 `camelCase`

```dart
// 好的示例
enum SortOrder {
  ascending,
  descending,
}

// 不好的示例
enum sort_order {
  ASCENDING,
  DESCENDING,
}
```

## 代码格式

### 缩进

- 使用 2 个空格缩进
- 不使用 Tab

### 行长度

- 每行最多 80 个字符
- 超过时适当换行

```dart
// 好的示例
final item = HistoryItem(
  title: 'Long title',
  subtitle: 'Long subtitle',
  metadata: {'key': 'value'},
);

// 不好的示例
final item = HistoryItem(title: 'Long title', subtitle: 'Long subtitle', metadata: {'key': 'value'});
```

### 尾随逗号

- 多行参数列表使用尾随逗号
- 有助于格式化和 diff

```dart
// 好的示例
final service = HistoryService(
  storageKey: 'history',
  maxItems: 100,
);

// 不好的示例
final service = HistoryService(
  storageKey: 'history',
  maxItems: 100
);
```

### 空行

- 类成员之间使用一个空行
- 逻辑块之间使用一个空行
- 不要有多个连续空行

```dart
class HistoryService {
  final String storageKey;
  final int maxItems;

  HistoryService({
    required this.storageKey,
    this.maxItems = 100,
  });

  Future<void> load() async {
    // 实现
  }

  Future<void> add(HistoryItem item) async {
    // 实现
  }
}
```

## 类型注解

### 公共 API

- 必须显式声明返回类型
- 必须显式声明参数类型

```dart
// 好的示例
Future<void> add(HistoryItem item) async {
  // 实现
}

List<HistoryItem> search(String query) {
  // 实现
}

// 不好的示例
add(item) async {
  // 实现
}

search(query) {
  // 实现
}
```

### 局部变量

- 可以省略类型（使用类型推断）
- 复杂类型建议显式声明

```dart
// 好的示例
final service = HistoryService(storageKey: 'history');
final items = service.items;

// 也可以
final HistoryService service = HistoryService(storageKey: 'history');
final List<HistoryItem> items = service.items;
```

## 文档注释

### 公共 API

- 所有公共类、方法、属性必须有文档注释
- 使用 `///` 三斜线注释
- 第一行是简短描述（一句话）
- 详细说明另起段落
- 包含使用示例

```dart
/// 历史记录服务。
///
/// 提供历史记录的增删改查和持久化功能。
///
/// ## 使用示例
///
/// ```dart
/// final service = HistoryService(storageKey: 'app_history');
/// await service.load();
/// await service.add(HistoryItem(title: 'Test'));
/// ```
class HistoryService {
  /// 添加历史记录项。
  ///
  /// 参数:
  /// - [item]: 要添加的历史项
  ///
  /// 自动保存到本地存储。
  Future<void> add(HistoryItem item) async {
    // 实现
  }
}
```

### 私有成员

- 复杂逻辑使用行内注释
- 使用 `//` 双斜线注释

```dart
Future<void> _save() async {
  // 序列化为 JSON
  final json = jsonEncode({
    'items': items.map((item) => item.toJson()).toList(),
  });
  
  // 保存到本地存储
  await _prefs.setString(storageKey, json);
}
```

## 最佳实践

### 使用 const

- 尽可能使用 `const` 构造函数
- 编译时常量使用 `const`

```dart
// 好的示例
const item = HistoryItem(
  id: 'test',
  title: 'Test',
  timestamp: null,
);

// 不好的示例
final item = HistoryItem(
  id: 'test',
  title: 'Test',
  timestamp: null,
);
```

### 使用 final

- 不可变变量使用 `final`
- 优先使用 `final` 而不是 `var`

```dart
// 好的示例
final service = HistoryService(storageKey: 'history');
final items = service.items;

// 不好的示例
var service = HistoryService(storageKey: 'history');
var items = service.items;
```

### 避免 null

- 使用非空类型
- 必要时使用 `?` 标记可空类型
- 使用 `required` 标记必需参数

```dart
// 好的示例
class HistoryItem {
  final String id;
  final String title;
  final String? subtitle;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;
  
  HistoryItem({
    String? id,
    required this.title,
    this.subtitle,
    DateTime? timestamp,
    this.metadata,
  })  : id = id ?? _generateId(),
        timestamp = timestamp ?? DateTime.now();
}

// 不好的示例
class HistoryItem {
  String? id;
  String? title;
  String? subtitle;
  DateTime? timestamp;
  
  HistoryItem({
    this.id,
    this.title,
    this.subtitle,
    this.timestamp,
  });
}
```

### 使用命名参数

- 多个参数时使用命名参数
- 提高可读性

```dart
// 好的示例
final service = HistoryService(
  storageKey: 'history',
  maxItems: 100,
);

// 不好的示例
final service = HistoryService('history', 100);
```

### 错误处理

- 使用异常处理错误情况
- 提供有意义的错误信息
- 文档中说明可能抛出的异常

```dart
/// 从 JSON 字符串导入历史记录。
///
/// 抛出 [FormatException] 如果 JSON 格式错误。
Future<void> importFromJson(String jsonString) async {
  try {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    // ...
  } catch (e) {
    throw FormatException('Invalid JSON format: $e');
  }
}
```

### 异步操作

- 使用 `async`/`await`
- 正确处理异步错误

```dart
// 好的做法
Future<void> loadHistory() async {
  try {
    await service.load();
  } catch (e) {
    print('Failed to load: $e');
  }
}

// 不好的做法
void loadHistory() {
  service.load().then((_) {
    // 成功
  }).catchError((e) {
    print('Failed: $e');
  });
}
```

## 测试风格

### 测试命名

- 使用描述性的测试名称
- 说明测试的内容和期望

```dart
test('添加历史项应该增加列表长度', () async {
  final service = HistoryService(storageKey: 'test');
  final initialLength = service.items.length;
  
  await service.add(HistoryItem(title: 'Test'));
  
  expect(service.items.length, initialLength + 1);
});
```

### 测试组织

- 使用 `group` 组织相关测试
- 使用 `setUp` 和 `tearDown` 管理测试状态

```dart
group('HistoryService', () {
  late HistoryService service;

  setUp(() {
    service = HistoryService(storageKey: 'test');
  });

  tearDown(() async {
    await service.clear();
  });

  group('添加操作', () {
    test('添加单个项', () async {
      await service.add(HistoryItem(title: 'Test'));
      expect(service.items.length, 1);
    });

    test('批量添加', () async {
      await service.addAll([
        HistoryItem(title: 'Test 1'),
        HistoryItem(title: 'Test 2'),
      ]);
      expect(service.items.length, 2);
    });
  });

  group('搜索操作', () {
    test('搜索标题', () async {
      await service.add(HistoryItem(title: 'Calculation'));
      final results = service.search('Calc');
      expect(results.length, 1);
    });
  });
});
```

### 测试覆盖

- 测试正常情况
- 测试边界情况
- 测试错误情况

```dart
group('search', () {
  test('正常搜索', () {
    final results = service.search('test');
    expect(results, isNotEmpty);
  });

  test('空查询返回所有项', () {
    final results = service.search('');
    expect(results.length, service.items.length);
  });

  test('无匹配返回空列表', () {
    final results = service.search('nonexistent');
    expect(results, isEmpty);
  });
});
```

## Widget 规范

### StatelessWidget vs StatefulWidget

- 无状态使用 StatelessWidget
- 有状态使用 StatefulWidget

```dart
// 无状态
class HistoryItemWidget extends StatelessWidget {
  final HistoryItem item;

  const HistoryItemWidget({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(item.title),
      subtitle: Text(item.subtitle ?? ''),
    );
  }
}

// 有状态
class HistoryList extends StatefulWidget {
  final HistoryService service;

  const HistoryList({
    Key? key,
    required this.service,
  }) : super(key: key);

  @override
  State<HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<HistoryList> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.service.items.length,
      itemBuilder: (context, index) {
        return HistoryItemWidget(
          item: widget.service.items[index],
        );
      },
    );
  }
}
```

## 工具

### 格式化

```bash
# 格式化所有文件
dart format .

# 检查格式（不修改）
dart format --output=none --set-exit-if-changed .
```

### 分析

```bash
# 运行代码分析
flutter analyze

# 修复可自动修复的问题
dart fix --apply
```

### 测试

```bash
# 运行所有测试
flutter test

# 运行特定测试
flutter test test/history_service_test.dart

# 生成覆盖率报告
flutter test --coverage
```

---

遵循这些规范将帮助保持代码库的一致性和可维护性。

**文档版本**: 1.0  
**创建日期**: 2026-03-06  
**作者**: ZenKitX Team
