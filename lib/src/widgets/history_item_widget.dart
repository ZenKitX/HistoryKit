import 'package:flutter/material.dart';
import '../models/history_item.dart';

/// Widget for displaying a single history item
class HistoryItemWidget extends StatelessWidget {
  const HistoryItemWidget({
    required this.item,
    super.key,
    this.onTap,
    this.onLongPress,
    this.trailing,
    this.leading,
    this.showTimestamp = true,
    this.titleStyle,
    this.subtitleStyle,
    this.timestampStyle,
  });

  final HistoryItem item;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget? trailing;
  final Widget? leading;
  final bool showTimestamp;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final TextStyle? timestampStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: titleStyle ??
                        theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle!,
                      style: subtitleStyle ??
                          theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodySmall?.color,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (showTimestamp) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.formattedTime,
                      style: timestampStyle ??
                          theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.6),
                          ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
