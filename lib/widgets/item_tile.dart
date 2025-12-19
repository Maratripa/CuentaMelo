import 'package:flutter/material.dart';
import '../models/item.dart';
import '../theme/theme_extension.dart';

class ItemTile extends StatelessWidget {
  final Item item;
  // Callbacks for user interaction
  final VoidCallback onAddEntry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onEmojiTap;

  const ItemTile({
    super.key,
    required this.item,
    required this.onAddEntry,
    required this.onEdit,
    required this.onDelete,
    required this.onEmojiTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.theme.bgLight,
        borderRadius: BorderRadius.circular(16), // Rounded corners
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 1. The main content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Area
                Padding(
                  padding: const EdgeInsets.only(
                    right: 24.0,
                  ), // Space for menu icon
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.theme.text,
                      height: 1.2, // Tighter line height
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const Spacer(), // Pushes everything below to the bottom
                // Bottom area: Emoji (Left) and Count/ADD (Right)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left: The emoji in a white circle
                    GestureDetector(
                      onTap: onEmojiTap,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: context.theme.borderMuted,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            item.emoji,
                            style: const TextStyle(fontSize: 45),
                          ),
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Right: The count and button
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '${item.count}',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // The ADD pill button
                        SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: onAddEntry,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: context.theme.primary,
                              foregroundColor: context.theme.bg,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              shape: const StadiumBorder(), // Pill shape
                            ),
                            child: const Text(
                              "ADD",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. The hidden menu (top right)
          Positioned(
            top: 0,
            right: 0,
            child: PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: context.theme.textMuted,
                size: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete,
                        size: 20,
                        color: context.theme.secondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(color: context.theme.secondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
