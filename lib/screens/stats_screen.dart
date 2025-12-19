import 'package:flutter/material.dart';
import '../models/item.dart';
import '../theme/theme_extension.dart';
import '../widgets/stats_summary_card.dart';
import '../widgets/stats_popularity_card.dart';
import '../widgets/stats_frequency_charts.dart';
import '../widgets/stats_map_section.dart';

class StatsScreen extends StatefulWidget {
  final List<Item> items;
  final Item initialItem;

  const StatsScreen({
    super.key,
    required this.items,
    required this.initialItem,
  });

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Item _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialItem;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: context.theme.bgDark,
        backgroundColor: context.theme.primary,
        title: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedItem.id,
            icon: Icon(Icons.arrow_drop_down, color: context.theme.bgDark),
            dropdownColor: context.theme.primary,
            borderRadius: BorderRadius.circular(16),
            style: TextStyle(
              color: context.theme.bgDark,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            onChanged: (String? newId) {
              if (newId != null) {
                setState(() {
                  _selectedItem = widget.items.firstWhere((i) => i.id == newId);
                });
              }
            },
            items: widget.items.map<DropdownMenuItem<String>>((Item item) {
              return DropdownMenuItem<String>(
                value: item.id,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(item.emoji),
                    const SizedBox(width: 8),
                    Text(item.name, overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            }).toList(),
            selectedItemBuilder: (BuildContext context) {
              return widget.items.map<Widget>((Item item) {
                return Row(
                  children: [
                    Text(item.emoji),
                    const SizedBox(width: 8),
                    Text(
                      item.name,
                      style: TextStyle(
                        color: context.theme.bgDark,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            StatsSummaryCard(item: _selectedItem),
            const SizedBox(height: 16),
            StatsPopularityCard(item: _selectedItem),
            const SizedBox(height: 16),
            StatsFrequencyCharts(item: _selectedItem),
            const SizedBox(height: 16),
            StatsMapSection(item: _selectedItem),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
