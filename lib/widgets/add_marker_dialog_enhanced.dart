import 'package:flutter/material.dart';
import '../services/location_services.dart';

class AddMarkerDialog extends StatefulWidget {
  final String markerType;
  final Function(String, Map<String, String>) onLocationSelected;
  final LocationService locationService;

  const AddMarkerDialog({
    Key? key,
    required this.markerType,
    required this.onLocationSelected,
    required this.locationService,
  }) : super(key: key);

  @override
  State<AddMarkerDialog> createState() => _AddMarkerDialogState();
}

class _AddMarkerDialogState extends State<AddMarkerDialog> {
  String _selectedLocation = 'current';
  final Map<String, String> _attributes = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeAttributes();
  }

  void _initializeAttributes() {
    if (widget.markerType == 'Tower') {
      _attributes.addAll({
        'Tower ID': '',
        'Height (m)': '',
        'Capacity (MW)': '',
        'Voltage Level (kV)': '',
        'Installation Date': '',
        'Maintenance Status': 'Operational',
        'Condition': 'Good',
        'Last Inspection': '',
        'Owner/Operator': 'KPTCL',
        'Contact Info': '',
      });
    } else if (widget.markerType == 'Substation') {
      _attributes.addAll({
        'Substation ID': '',
        'Capacity (MVA)': '',
        'Voltage Levels (kV)': '',
        'Status': 'Operational',
        'Installation Date': '',
        'Transformers Count': '',
        'Last Inspection': '',
        'Operator': 'KPTCL',
      });
    }
  }

  Future<void> _pickDate(String key) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _attributes[key] = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _saveMarker() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Validate that required fields are filled
      bool hasAllRequired = true;
      for (final value in _attributes.values) {
        if (value.isEmpty) {
          hasAllRequired = false;
          break;
        }
      }

      if (!hasAllRequired) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please fill all fields'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Call the callback with location option and attributes
      widget.onLocationSelected(_selectedLocation, _attributes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Add ${widget.markerType}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Location Selection
              const Text(
                'Select Location:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              RadioListTile<String>(
                title: const Text('Current Location'),
                subtitle: const Text('Use GPS to get your location'),
                value: 'current',
                groupValue: _selectedLocation,
                onChanged: (value) {
                  setState(() {
                    _selectedLocation = value ?? 'current';
                  });
                },
              ),
              RadioListTile<String>(
                title: const Text('Choose Location Manually'),
                subtitle: const Text('Tap on the map to select location'),
                value: 'manual',
                groupValue: _selectedLocation,
                onChanged: (value) {
                  setState(() {
                    _selectedLocation = value ?? 'manual';
                  });
                },
              ),
              const SizedBox(height: 20),

              // Attributes Section
              const Text(
                'Details:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 12),

              // Display attribute fields
              ..._attributes.entries.map((entry) {
                final key = entry.key;
                final value = entry.value;

                // Check if this is a date field
                bool isDateField = key.toLowerCase().contains('date');

                // Check if this is a dropdown field
                bool isDropdown = key == 'Maintenance Status' ||
                    key == 'Condition' ||
                    key == 'Status' ||
                    key == 'Owner/Operator' ||
                    key == 'Operator';

                if (isDateField) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: InkWell(
                      onTap: () => _pickDate(key),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: key,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          suffixIcon: const Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          value.isEmpty ? 'Select date' : value,
                          style: TextStyle(
                            color: value.isEmpty ? Colors.grey : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                } else if (isDropdown) {
                  List<String> options = [];
                  if (key == 'Maintenance Status') {
                    options = ['Operational', 'Maintenance', 'Repair', 'Inactive'];
                  } else if (key == 'Condition') {
                    options = ['Good', 'Fair', 'Poor', 'Critical'];
                  } else if (key == 'Status') {
                    options = ['Operational', 'Maintenance', 'Repair', 'Inactive'];
                  } else if (key == 'Owner/Operator' || key == 'Operator') {
                    options = ['KPTCL', 'Other'];
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: DropdownButtonFormField<String>(
                      value: value.isEmpty ? options.first : value,
                      items: options.map((option) {
                        return DropdownMenuItem(
                          value: option,
                          child: Text(option),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          setState(() {
                            _attributes[key] = newValue;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: key,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: key,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      onChanged: (newValue) {
                        _attributes[key] = newValue;
                      },
                    ),
                  );
                }
              }).toList(),

              const SizedBox(height: 20),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveMarker,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : const Text('Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}