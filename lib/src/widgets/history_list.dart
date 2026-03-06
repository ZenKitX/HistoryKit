import 'package:flutter/material.dart';
import '../models/history_item.dart';
import '../services/history_service.dart';
import 'history_item_widget.dart';

/// Widget for displaying a list of history items with built-in features
class HistoryList extends StatefulWidget {
  const HistoryList({
    required this.service,
    super.key,
    this.onItemTap,
    this.onItemLongPress,
    this.itemBuilder,
    this.emptyBuilder,
    this.separatorBuilder,
    this.enableSwipeToDelete = true,
    this.enablePullToRefresh = false,
    this.onRefresh,
    this.showTimestamp = true,
    this.physics,
    this.padding,
  });

  final HistoryService service;
  final void Function(HistoryItem item)? onItemTap;
  final void Function(HistoryItem item)? onItemLongPress;
  final Widget Function(BuildContext context, HistoryItem item, int index)?
      itemBuilder;
  final Widget Function(BuildContext context)? emptyBuilder;
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  final bool enableSwipeToDelete;
  final bool enablePullToRefresh;
  final Future<void> Function()? onRefresh;
  final bool showTimestamp;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;

  @override
  State<HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<HistoryList> {
  @override
  Widget build(BuildContext context) {
    final items = widget.service.items;

    if (items.isEmpty) {
      return widget.emptyBuilder?.call(context) ?? _buildEmptyState();
    }

    Widget listView = ListView.separated(
      physics: widget.physics,
      padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 8.0),
      itemCount: items.length,
      separatorBuilder: widget.separatorBuilder ??
          (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = items[index];

        Widget itemWidget = widget.itemBuilder?.call(context, item, index) ??
            HistoryItemWidget(
              item: item,
              onTap: widget.onItemTap != null
                  ? () => widget.onItemTap!(item)
                  : null,
              onLongPress: widget.onItemLongPress != null
                  ? () => widget.onItemLongPress!(item)
                  : null,
              showTimestamp: widget.showTimestamp,
            );

        if (widget.enableSwipeToDelete) {
          itemWidget = Dismissible(
            key: Key(item.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16.0),
              color: Colors.red,
              child: const Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),
            onDismissed: (direction) async {
              await widget.service.removeAt(index);
              if (mounted) {
                setState(() {});
              }
            },
            child: itemWidget,
          );
        }

        return itemWidget;
      },
    );

    if (widget.enablePullToRefresh && widget.onRefresh != null) {
      listView = RefreshIndicator(
        onRefresh: () async {
          await widget.onRefresh!();
          if (mounted) {
            setState(() {});
          }
        },
        child: listView,
      );
    }

    return listView;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Theme.of(context).disabledColor,
          ),
          const SizedBox(height: 16),
          Text(
            'No history yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).disabledColor,
                ),
          ),
        ],
      ),
    );
  }
}
