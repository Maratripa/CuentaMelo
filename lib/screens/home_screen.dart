import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/storage_service.dart';
import '../services/logger.dart';
import '../models/item.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_tile.dart';
import '../widgets/emoji_selector.dart';
import '../widgets/entry_dialog.dart';
import '../theme/theme_extension.dart';
import 'stats_screen.dart';

class LifeTrackerHomePage extends StatefulWidget {
  const LifeTrackerHomePage({super.key});

  @override
  State<LifeTrackerHomePage> createState() => _LifeTrackerHomePageState();
}

class _LifeTrackerHomePageState extends State<LifeTrackerHomePage>
    with WidgetsBindingObserver {
  final StorageService _storageService = StorageService();
  List<Item> _counters = [];

  // Location state
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStreamSubscription;

  @override
  void initState() {
    super.initState();
    Log.i("🚀 LifeTracker App Initializing...");

    // Register observer: tell flutter to notify us when app state changes
    WidgetsBinding.instance.addObserver(this);

    _loadData();
    _startLocationUpdates();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopLocationUpdates();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App came to foreground -> turn gps on
      Log.i("📱 App Resumed: Starting GPS tracking");
      _startLocationUpdates();
    } else if (state == AppLifecycleState.paused) {
      // App went to background -> turn gps off
      Log.i("⏸️ App Paused: Stopping GPS to save battery");
      _stopLocationUpdates();
    }
  }

  Future<void> _startLocationUpdates() async {
    // Prevent starting multiple streams
    if (_positionStreamSubscription != null) return;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    // Start listening
    _positionStreamSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 100,
          ),
        ).listen((Position position) {
          if (mounted) {
            setState(() {
              _currentPosition = position;
            });

            Log.d(
              "📍 Location updated: ${position.latitude}, ${position.longitude}",
            );
          }
        });
  }

  void _stopLocationUpdates() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }

  // Helper to load data
  void _loadData() async {
    List<Item> loadedItems = await _storageService.loadItems();
    setState(() {
      _counters = loadedItems;
    });

    Log.i("💾 Loaded ${_counters.length} items from storage");
  }

  // Helper to save data
  Future<void> _saveData() async {
    try {
      await _storageService.saveItems(_counters);
      Log.d("💾 Data saved successfully");
    } catch (e, stack) {
      Log.e("🔥 FAILED to save data!", e, stack);
    }
  }

  void _addItem(String name, String emoji) {
    Log.i("✨ Created new tracker: '$name' $emoji");
    setState(() {
      _counters.add(
        Item(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          emoji: emoji,
        ),
      );
    });
    _saveData();
  }

  void _deleteItem(String id) {
    final itemToDelete = _counters.firstWhere((c) => c.id == id);

    if (itemToDelete.entries.isNotEmpty) {
      _showDeleteConfirmationDialog(itemToDelete);
    } else {
      _performDeletion(itemToDelete);
    }
  }

  void _performDeletion(Item item) {
    Log.w(
      "🗑️ User deleted item: '${item.name}' (ID: ${item.id}) with ${item.entries.length} entries",
    );

    setState(() {
      _counters.removeWhere((c) => c.id == item.id);
    });

    _saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: context.theme.bgLight,
        content: Text(
          'Deleted ${item.name}',
          style: TextStyle(color: context.theme.text),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _addEntryToItem(
    Item item,
    int quantity,
    DateTime date,
    String note,
    double? lat,
    double? long,
  ) {
    Log.i("➕ Added entry to '${item.name}': Qty $quantity, Note: '$note'");

    if (lat != null) Log.d("📍 Entry tagged at: $lat, $long");

    setState(() {
      item.entries.add(
        TrackerEntry(
          quantity: quantity,
          date: date,
          note: note,
          latitude: lat,
          longitude: long,
        ),
      );
    });
    _saveData();
  }

  void _editItemDetails(Item item, String newName, String newEmoji) {
    setState(() {
      item.name = newName;
      item.emoji = newEmoji;
    });
    _saveData();
  }

  Future<void> _exportData() async {
    final String jsonString = jsonEncode(
      _counters.map((e) => e.toMap()).toList(),
    );

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/life_tracker_export.json');
    await file.writeAsString(jsonString);

    final params = ShareParams(
      text: 'Here is my Life Tracker data!',
      files: [XFile(file.path)],
    );

    final result = await SharePlus.instance.share(params);

    if (result.status == ShareResultStatus.success) {
      Log.d("✅ Data shared successfully");
    } else {
      Log.e("🔥 FAILED to share data!");
    }
  }

  void _showAddCounterDialog() {
    final TextEditingController nameController = TextEditingController();
    String selectedEmoji = '📝';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Add New Counter',
            style: TextStyle(color: context.theme.text),
          ),
          backgroundColor: context.theme.bgLight,
          content: Row(
            children: [
              EmojiSelector(
                onEmojiSelected: (emoji) {
                  selectedEmoji = emoji;
                },
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    hintText: 'Enter item name (e.g., "Bananas eaten")',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  _addItem(nameController.text.trim(), selectedEmoji);
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(Item item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete "${item.name}"'),
          content: Text(
            'This item has ${item.entries.length} entries.\n\nAre you sure you want to delete it? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _performDeletion(item);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _showEditCountDialog(Item item) {
    final TextEditingController nameController = TextEditingController(
      text: item.name,
    );
    String selectedEmoji = item.emoji;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Item'),
          content: Row(
            children: [
              EmojiSelector(
                onEmojiSelected: (emoji) {
                  selectedEmoji = emoji;
                },
                initialEmoji: selectedEmoji,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Item Name",
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  _editItemDetails(
                    item,
                    nameController.text.trim(),
                    selectedEmoji,
                  );
                }
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showEntryDialog(Item item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return EntryDialog(
          item: item,
          initialPosition: _currentPosition,
          // The dialog gives us the clean data; we just save it.
          onSubmit: (quantity, date, note, latitude, longitude) {
            _addEntryToItem(item, quantity, date, note, latitude, longitude);
          },
        );
      },
    );
  }

  void _navigateToStats(Item item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StatsScreen(items: _counters, initialItem: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.theme.primary,
        foregroundColor: context.theme.bg,
        title: const Text('CuentaMelo'),
        elevation: 2,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'export') {
                _exportData();
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                  value: 'export',
                  child: Row(
                    children: [
                      Icon(Icons.download, color: context.theme.text),
                      const SizedBox(width: 8),
                      const Text('Export JSON'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: _counters.isEmpty
          ? const EmptyState()
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _counters.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemBuilder: (context, index) {
                final item = _counters[index];
                return ItemTile(
                  item: item,
                  onAddEntry: () => _showEntryDialog(item),
                  onEdit: () => _showEditCountDialog(item),
                  onDelete: () => _deleteItem(item.id),
                  onEmojiTap: () => _navigateToStats(item),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: context.theme.primary,
        foregroundColor: context.theme.bg,
        onPressed: _showAddCounterDialog,
        tooltip: 'Add Counter',
        child: const Icon(Icons.add),
      ),
    );
  }
}
