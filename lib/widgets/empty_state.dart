import 'package:flutter/material.dart';
import '../theme/theme_extension.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.track_changes, size: 64, color: context.theme.text),
          const SizedBox(height: 16),
          Text(
            'No counters yet',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: context.theme.textMuted),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add your first counter',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.theme.textMuted),
          ),
        ],
      ),
    );
  }
}
