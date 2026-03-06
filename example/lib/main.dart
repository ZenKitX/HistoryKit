import 'package:flutter/material.dart';
import 'package:history_kit/history_kit.dart';

void main() {
  runApp(const HistoryKitExample());
}

class HistoryKitExample extends StatelessWidget {
  const HistoryKitExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HistoryKit Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HistoryDemoPage(),
    );
  }
}

class HistoryDemoPage extends StatefulWidget {
  const HistoryDemoPage({super.key});

  @override
  State<HistoryDemoPage> createState() => _HistoryDemoPageState();
}

class _HistoryDemoPageState extends State<HistoryDemoPage> {
  late HistoryService _historyService;
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _historyService = HistoryService(
      storageKey: 'example_history',
      maxItems: 50,
    );
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    await _historyService.load();
    setState(() {});
  }

  Future<void> _addItem() async {
    if (_titleController.text.isEmpty) return;

    final item = HistoryItem(
      title: _titleController.text,
      subtitle:
          _subtitleController.text.isEmpty ? null : _subtitleController.text,
      metadata: {
        'type': 'manual',
        'source': 'example_app',
      },
    );

    await _historyService.add(item);
    _titleController.clear();
    _subtitleController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final stats = _historyService.getStatistics();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HistoryKit Example'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              await _historyService.clear();
              setState(() {});
            },
            tooltip: 'Clear all',
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics Card
          Card(
            margin: const EdgeInsets.all(16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Total', stats['total']!),
                  _buildStatItem('Today', stats['today']!),
                  _buildStatItem('This Week', stats['thisWeek']!),
                ],
              ),
            ),
          ),

          // Add Item Form
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _subtitleController,
                    decoration: const InputDecoration(
                      labelText: 'Subtitle (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Item'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // History List
          Expanded(
            child: HistoryList(
              service: _historyService,
              enableSwipeToDelete: true,
              enablePullToRefresh: true,
              onRefresh: _loadHistory,
              onItemTap: (item) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Tapped: ${item.title}')),
                );
              },
              onItemLongPress: (item) {
                _showItemDetails(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  void _showItemDetails(HistoryItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Item Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${item.id}'),
            const SizedBox(height: 8),
            Text('Title: ${item.title}'),
            if (item.subtitle != null) ...[
              const SizedBox(height: 8),
              Text('Subtitle: ${item.subtitle}'),
            ],
            const SizedBox(height: 8),
            Text('Time: ${item.formattedTime}'),
            if (item.metadata != null) ...[
              const SizedBox(height: 8),
              Text('Metadata: ${item.metadata}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }
}
