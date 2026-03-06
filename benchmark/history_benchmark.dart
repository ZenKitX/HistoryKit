// ignore_for_file: avoid_print, avoid_relative_lib_imports

/// Benchmark tests for HistoryKit.
///
/// Run with: dart run benchmark/history_benchmark.dart
library;

import '../lib/history_kit.dart';

void main() async {
  print('=== HistoryKit Performance Benchmark ===\n');

  // Warm up
  print('Warming up...');
  final warmupService = HistoryService(storageKey: 'warmup', maxItems: 100);
  for (int i = 0; i < 100; i++) {
    await warmupService.add(HistoryItem(
      title: 'Warmup $i',
      subtitle: 'Test item',
    ));
  }
  print('Warm up complete.\n');

  // Run benchmarks
  await benchmarkAddItems();
  await benchmarkSearch();
  await benchmarkFilter();
  await benchmarkPersistence();
  await benchmarkStatistics();

  print('\n=== Benchmark Complete ===');
}

Future<void> benchmarkAddItems() async {
  print('--- Add Items Benchmark ---');

  final service = HistoryService(storageKey: 'bench_add', maxItems: 10000);

  final stopwatch = Stopwatch()..start();
  const iterations = 1000;

  for (int i = 0; i < iterations; i++) {
    await service.add(HistoryItem(
      title: 'Item $i',
      subtitle: 'Test subtitle',
      metadata: {'index': i},
    ));
  }

  stopwatch.stop();
  final avgTime = stopwatch.elapsedMicroseconds / iterations;
  print('  Add item: ${avgTime.toStringAsFixed(2)} μs/op ($iterations ops)');
  print('');
}

Future<void> benchmarkSearch() async {
  print('--- Search Benchmark ---');

  final service = HistoryService(storageKey: 'bench_search', maxItems: 1000);

  // Prepare data
  for (int i = 0; i < 500; i++) {
    await service.add(HistoryItem(
      title: 'Calculation $i',
      subtitle: '2 + $i = ${2 + i}',
    ));
  }

  final queries = ['Calculation', '100', '2 +', 'xyz'];

  for (final query in queries) {
    final stopwatch = Stopwatch()..start();
    const iterations = 1000;

    for (int i = 0; i < iterations; i++) {
      service.search(query);
    }

    stopwatch.stop();
    final avgTime = stopwatch.elapsedMicroseconds / iterations;
    print(
        '  Search "$query": ${avgTime.toStringAsFixed(2)} μs/op ($iterations ops)');
  }
  print('');
}

Future<void> benchmarkFilter() async {
  print('--- Filter Benchmark ---');

  final service = HistoryService(storageKey: 'bench_filter', maxItems: 1000);

  // Prepare data
  final now = DateTime.now();
  for (int i = 0; i < 500; i++) {
    await service.add(HistoryItem(
      title: 'Item $i',
      subtitle: 'Test',
      timestamp: now.subtract(Duration(hours: i)),
    ));
  }

  final stopwatch = Stopwatch()..start();
  const iterations = 1000;

  for (int i = 0; i < iterations; i++) {
    service.getToday();
  }

  stopwatch.stop();
  final avgTime = stopwatch.elapsedMicroseconds / iterations;
  print('  Get today: ${avgTime.toStringAsFixed(2)} μs/op ($iterations ops)');

  final stopwatch2 = Stopwatch()..start();
  for (int i = 0; i < iterations; i++) {
    service.getThisWeek();
  }

  stopwatch2.stop();
  final avgTime2 = stopwatch2.elapsedMicroseconds / iterations;
  print(
      '  Get this week: ${avgTime2.toStringAsFixed(2)} μs/op ($iterations ops)');
  print('');
}

Future<void> benchmarkPersistence() async {
  print('--- Persistence Benchmark ---');

  final service = HistoryService(storageKey: 'bench_persist', maxItems: 1000);

  // Prepare data
  for (int i = 0; i < 100; i++) {
    await service.add(HistoryItem(
      title: 'Item $i',
      subtitle: 'Test subtitle',
    ));
  }

  // Benchmark save
  final stopwatch = Stopwatch()..start();
  const iterations = 100;

  for (int i = 0; i < iterations; i++) {
    await service.add(HistoryItem(title: 'Save test $i'));
  }

  stopwatch.stop();
  final avgSaveTime = stopwatch.elapsedMicroseconds / iterations;
  print(
      '  Save (with add): ${avgSaveTime.toStringAsFixed(2)} μs/op ($iterations ops)');

  // Benchmark load
  final stopwatch2 = Stopwatch()..start();
  const iterations2 = 100;

  for (int i = 0; i < iterations2; i++) {
    await service.load();
  }

  stopwatch2.stop();
  final avgLoadTime = stopwatch2.elapsedMicroseconds / iterations2;
  print('  Load: ${avgLoadTime.toStringAsFixed(2)} μs/op ($iterations2 ops)');
  print('');
}

Future<void> benchmarkStatistics() async {
  print('--- Statistics Benchmark ---');

  final service = HistoryService(storageKey: 'bench_stats', maxItems: 1000);

  // Prepare data
  final now = DateTime.now();
  for (int i = 0; i < 500; i++) {
    await service.add(HistoryItem(
      title: 'Item $i',
      timestamp: now.subtract(Duration(hours: i)),
    ));
  }

  final stopwatch = Stopwatch()..start();
  const iterations = 1000;

  for (int i = 0; i < iterations; i++) {
    service.getStatistics();
  }

  stopwatch.stop();
  final avgTime = stopwatch.elapsedMicroseconds / iterations;
  print(
      '  Get statistics: ${avgTime.toStringAsFixed(2)} μs/op ($iterations ops)');
  print('');
}
