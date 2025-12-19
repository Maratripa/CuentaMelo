import 'package:shared_preferences/shared_preferences.dart';
import '../models/item.dart';

class StorageService {
  // A constant key to find our data
  static const String _kItemsKey = 'life_tracker_items';

  // SAVE: Takes a list of Items, turns them into Strings, saves to phone
  Future<void> saveItems(List<Item> items) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Convert List<Item> -> List<String>
    final List<String> itemStrings = items.map((item) => item.toJson()).toList();

    await prefs.setStringList(_kItemsKey, itemStrings);
  }

  // LOAD: Takes a list of Strings from phone, turns them into List<Item>
  Future<List<Item>> loadItems() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Get the list of strings (or empty list if nothing saved yet)
    final List<String> itemStrings = prefs.getStringList(_kItemsKey) ?? [];

    // Convert List<String> -> List<Item>
    return itemStrings.map((str) => Item.fromJson(str)).toList();
  }
}