import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/logger.dart';
import '../models/item.dart';
import '../theme/theme_extension.dart';

class EntryDialog extends StatefulWidget {
  final Item item;
  final Position? initialPosition;
  final Function(
    int quantity,
    DateTime date,
    String note,
    double? lat,
    double? long,
  )
  onSubmit;

  const EntryDialog({
    super.key,
    required this.item,
    required this.onSubmit,
    this.initialPosition,
  });

  @override
  State<EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<EntryDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _quantityController;
  late TextEditingController _noteController;
  DateTime _selectedDate = DateTime.now();

  double? _latitude;
  double? _longitude;
  bool _isLoadingLocation = false;
  String _locationStatus = "No location tagged";

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: '1');
    _noteController = TextEditingController();

    if (widget.initialPosition != null) {
      _latitude = widget.initialPosition!.latitude;
      _longitude = widget.initialPosition!.longitude;
      _locationStatus =
          "${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}";
    } else {
      _locationStatus = "Location unavailable";
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      // Check if services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled.';
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied.';
      }

      // Get position
      Position position = await Geolocator.getCurrentPosition();

      if (mounted) {
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          _locationStatus =
              "${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}";
          _isLoadingLocation = false;
        });
      }
    } catch (e, stack) {
      Log.e("Failed to get GPS permissions", e, stack);
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  void _clearLocation() {
    setState(() {
      _latitude = null;
      _longitude = null;
      _locationStatus = "Location removed";
    });
  }

  Future<void> _pickDateTime() async {
    // Show date picker
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date == null) return;

    if (!mounted) return; // Check if widget is still active

    // Show time picker
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );

    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _formatDateTime(DateTime dt) {
    final String datePart =
        "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
    final String timePart =
        "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    return "$datePart $timePart";
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final int qty = int.tryParse(_quantityController.text)!;
      final String note = _noteController.text.trim();
      // Pass data back to parent
      widget.onSubmit(qty, _selectedDate, note, _latitude, _longitude);
      Navigator.of(context).pop(); // Close dialog
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Text(widget.item.emoji),
          const SizedBox(width: 8),
          Expanded(child: Text('Add to ${widget.item.name}')),
        ],
      ),
      content: SingleChildScrollView(
        // Prevents overflow when keyboard opens
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Quantity field
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  icon: Icon(Icons.tag),
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a number';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Must be a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Location field
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 0, right: 16.0),
                    child: Icon(Icons.pin_drop),
                  ),

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: context.theme.text),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _locationStatus,
                              style: TextStyle(
                                fontSize: 13,
                                color: _latitude != null
                                    ? context.theme.text
                                    : context.theme.textMuted,
                              ),
                            ),
                          ),

                          if (_isLoadingLocation)
                            const CircularProgressIndicator(strokeWidth: 2)
                          else ...[
                            IconButton(
                              icon: Icon(
                                Icons.my_location,
                                color: context.theme.info,
                              ),
                              onPressed: _getCurrentLocation,
                              tooltip: "Update location",
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: context.theme.danger,
                              ),
                              onPressed: _latitude != null
                                  ? _clearLocation
                                  : null,
                              tooltip: "Remove location",
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (Optional)',
                  hintText: 'e.g. Home, Gym',
                  icon: Icon(Icons.edit_location_alt),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDateTime,
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),

                  decoration: BoxDecoration(
                    border: Border.all(color: context.theme.text),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _formatDateTime(_selectedDate),
                          style: TextStyle(
                            fontSize: 16,
                            color: context.theme.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        ElevatedButton(onPressed: _submit, child: const Text("Add")),
      ],
    );
  }
}
