import 'package:flutter/material.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import '../theme/theme_extension.dart';

class EmojiSelector extends StatefulWidget {
  final Function(String) onEmojiSelected;
  final String initialEmoji;

  const EmojiSelector({
    super.key,
    required this.onEmojiSelected,
    this.initialEmoji = '📝',
  });

  @override
  State<EmojiSelector> createState() => _EmojiSelectorState();
}

class _EmojiSelectorState extends State<EmojiSelector> {
  late String _selectedEmoji;

  @override
  void initState() {
    super.initState();
    _selectedEmoji = widget.initialEmoji;
  }

  void _showEmojiPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

        return Padding(
          padding: EdgeInsets.only(
            bottom: keyboardHeight + 24.0,
            left: 12.0,
            right: 12.0,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: context.theme.bgLight,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: EmojiPicker(
                onEmojiSelected: (category, emoji) {
                  setState(() {
                    _selectedEmoji = emoji.emoji;
                  });
                  widget.onEmojiSelected(_selectedEmoji);
                  Navigator.pop(context);
                },
                config: Config(
                  height: 256,
                  checkPlatformCompatibility: true,

                  viewOrderConfig: const ViewOrderConfig(
                    top: EmojiPickerItem.searchBar,
                    middle: EmojiPickerItem.emojiView,
                    bottom: EmojiPickerItem.categoryBar,
                  ),

                  emojiViewConfig: EmojiViewConfig(
                    backgroundColor: context.theme.bgLight,
                  ),

                  skinToneConfig: const SkinToneConfig(),

                  categoryViewConfig: CategoryViewConfig(
                    backgroundColor: context.theme.bgLight,
                    dividerColor: context.theme.bgLight,
                    indicatorColor: context.theme.primary,
                    iconColorSelected: context.theme.text,
                    iconColor: context.theme.text,
                    categoryIcons: const CategoryIcons(
                      recentIcon: Icons.access_time_outlined,
                      smileyIcon: Icons.emoji_emotions_outlined,
                      animalIcon: Icons.cruelty_free_outlined,
                      foodIcon: Icons.coffee_outlined,
                      activityIcon: Icons.sports_soccer_outlined,
                      travelIcon: Icons.directions_car_filled_outlined,
                      objectIcon: Icons.lightbulb_outline,
                      symbolIcon: Icons.emoji_symbols_outlined,
                      flagIcon: Icons.flag_outlined,
                    ),
                  ),

                  searchViewConfig: SearchViewConfig(
                    backgroundColor: context.theme.bgLight,
                    buttonIconColor: context.theme.text,
                  ),

                  bottomActionBarConfig: BottomActionBarConfig(
                    backgroundColor: context.theme.bgLight,
                    buttonColor: context.theme.bgLight,
                    buttonIconColor: context.theme.text,
                    showBackspaceButton: false,
                    showSearchViewButton: true,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showEmojiPicker,
      child: CircleAvatar(
        backgroundColor: context.theme.bgLight,
        child: Text(_selectedEmoji, style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}
