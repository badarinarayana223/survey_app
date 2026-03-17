import 'package:flutter/material.dart';
import '../models/marker_data.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class MarkerAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;

  const MarkerAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
  }) : super(key: key);

  @override
  State<MarkerAttributesDialog> createState() => _MarkerAttributesDialogState();
}

class _MarkerAttributesDialogState extends State<MarkerAttributesDialog> {
  late Map<String, String> _attributes;
  final DatabaseService _databaseService = DatabaseService();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  final Map<String, String> _validationErrors = {};

  // Tower attributes (10 total - ALL MANDATORY)
  final List<String> _towerAttributes = [
    'Tower ID',
    'Height (m)',
    'Capacity (MW)',
    'Voltage Level (kV)',
    'Installation Date',
    'Maintenance Status',
    'Condition',
    'Last Inspection',
    'Owner/Operator',
    'Contact Info',
  ];

  // Substation attributes (8 total - ALL MANDATORY)
  final List<String> _substationAttributes = [
    'Substation ID',
    'Capacity (MVA)',
    'Voltage Levels (kV)',
    'Status',
    'Installation Date',
    'Transformers Count',
    'Last Inspection',
    'Operator',
  ];

  // Transmission Line attributes (8 total - ALL MANDATORY)
  final List<String> _transmissionLineAttributes = [
    'Line ID',
    'Voltage (kV)',
    'Circuits',
    'Length (km)',
    'Conductor Type',
    'Status',
    'Owner',
    'Construction Year',
  ];

  @override
  void initState() {
    super.initState();
   // _attributes = Map.from(widget.markerData.attributes);
  }

  Future<void> _saveAttributes() async {
    // Validate all mandatory fields
    if (!_validateAllFields()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all mandatory fields'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedMarker = widget.markerData.copyWith(
        attributes: _attributes,
        timestamp: DateTime.now(),
      );

      // Save to database first (offline)
      await _databaseService.updateMarker(updatedMarker);

      // Try to sync with API
      final synced = await _apiService.updateMarker(updatedMarker);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              synced ? 'Saved and synced successfully' : 'Saved locally (will sync when online)',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
        widget.onMarkerUpdated();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving attributes: $e'),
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

  bool _validateAllFields() {
    _validationErrors.clear();
    final attributesList = _getAttributesList();

    for (final attr in attributesList) {
      final value = _attributes[attr]?.trim() ?? '';
      if (value.isEmpty) {
        _validationErrors[attr] = 'This field is mandatory';
      }
    }

    setState(() {});
    return _validationErrors.isEmpty;
  }

  Future<void> _deleteMarker() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Marker'),
        content: Text(
          'Are you sure you want to delete this ${widget.markerData.type} marker?\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() {
                _isLoading = true;
              });

              try {
                // Try to delete from API
                await _apiService.deleteMarker(widget.markerData.id);

                // Delete from local database
                await _databaseService.deleteMarker(widget.markerData.id);

                widget.onMarkerUpdated();

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Marker deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error deleting marker: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  setState(() {
                    _isLoading = false;
                  });
                }
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getAttributesList() {
    switch (widget.markerData.type) {
      case 'Tower':
        return _towerAttributes;
      case 'Substation':
        return _substationAttributes;
      case 'TransmissionLine':
        return _transmissionLineAttributes;
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> attributesList = _getAttributesList();
    Color headerColor = widget.markerData.type == 'Tower'
        ? Colors.red.shade600
        : widget.markerData.type == 'Substation'
        ? Colors.orange.shade600
        : Colors.purple.shade600;

    IconData headerIcon = widget.markerData.type == 'Tower'
        ? Icons.electric_bolt
        : widget.markerData.type == 'Substation'
        ? Icons.electrical_services
        : Icons.cable;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.markerData.type} Attributes',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Coordinates: ${widget.markerData.latitude.toStringAsFixed(4)}, ${widget.markerData.longitude.toStringAsFixed(4)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'All fields are mandatory *',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.yellow,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  headerIcon,
                  color: Colors.white,
                  size: 32,
                ),
              ],
            ),
          ),

          // Attributes List
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Fields: ${attributesList.length} (All Required)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: attributesList.length,
                    itemBuilder: (context, index) {
                      String attributeName = attributesList[index];
                      String currentValue = _attributes[attributeName] ?? '';
                      String? error = _validationErrors[attributeName];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildAttributeField(
                              attributeName,
                              currentValue,
                              index,
                              attributesList,
                            ),
                            if (error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  error,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Action Buttons at Bottom
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.grey.shade200,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Delete Button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _deleteMarker,
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),

                // Cancel Button
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),

                // Save Button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveAttributes,
                  icon: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  )
                      : const Icon(Icons.save),
                  label: const Text('Save'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttributeField(
      String attributeName,
      String currentValue,
      int index,
      List<String> attributesList,
      ) {
    bool isDropdown = _shouldBeDropdown(attributeName);
    bool isDate = attributeName.toLowerCase().contains('date');
    bool isNumeric = attributeName.toLowerCase().contains('(') &&
        (attributeName.contains('m)') ||
            attributeName.contains('mw)') ||
            attributeName.contains('kv)') ||
            attributeName.contains('mva)') ||
            attributeName.contains('km)'));

    if (isDropdown) {
      return _buildDropdownField(attributeName, currentValue);
    } else if (isDate) {
      return _buildDateField(attributeName, currentValue);
    } else {
      return _buildTextField(attributeName, currentValue, isNumeric);
    }
  }

  bool _shouldBeDropdown(String attributeName) {
    String lower = attributeName.toLowerCase();
    return lower.contains('status') ||
        lower.contains('condition') ||
        lower.contains('maintenance');
  }

  Widget _buildTextField(String label, String value, bool isNumeric) {
    return TextFormField(
      initialValue: value,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Enter $label (required)',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        errorText: _validationErrors[label],
      ),
      onChanged: (newValue) {
        setState(() {
          _attributes[label] = newValue;
          _validationErrors.remove(label);
        });
      },
    );
  }

  Widget _buildDropdownField(String label, String value) {
    List<String> options = _getDropdownOptions(label);

    return DropdownButtonFormField<String>(
      value: value.isNotEmpty && options.contains(value) ? value : null,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        errorText: _validationErrors[label],
      ),
      items: options.map((option) {
        return DropdownMenuItem(
          value: option,
          child: Text(option),
        );
      }).toList(),
      onChanged: (newValue) {
        if (newValue != null) {
          setState(() {
            _attributes[label] = newValue;
            _validationErrors.remove(label);
          });
        }
      },
    );
  }

  Widget _buildDateField(String label, String value) {
    TextEditingController dateController = TextEditingController(text: value);

    return TextFormField(
      controller: dateController,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'YYYY-MM-DD (required)',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        suffixIcon: const Icon(Icons.calendar_today),
        errorText: _validationErrors[label],
      ),
      onTap: () async {
        DateTime? selectedDate = await showDatePicker(
          context: context,
          initialDate: value.isNotEmpty
              ? DateTime.parse(value)
              : DateTime.now(),
          firstDate: DateTime(1950),
          lastDate: DateTime.now(),
        );

        if (selectedDate != null) {
          String formattedDate =
              '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
          dateController.text = formattedDate;
          setState(() {
            _attributes[label] = formattedDate;
            _validationErrors.remove(label);
          });
        }
      },
    );
  }

  List<String> _getDropdownOptions(String label) {
    String lower = label.toLowerCase();

    if (lower.contains('status')) {
      return ['Active', 'Inactive', 'Under Maintenance', 'Decommissioned'];
    } else if (lower.contains('condition')) {
      return ['Excellent', 'Good', 'Fair', 'Poor', 'Critical'];
    } else if (lower.contains('maintenance')) {
      return ['Scheduled', 'Completed', 'Pending', 'Not Required'];
    }

    return [];
  }
}