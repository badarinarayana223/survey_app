import 'package:flutter/material.dart';
import '../models/marker_data.dart';
import '../services/storage_service.dart';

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
  final StorageService _storageService = StorageService();
  bool _isLoading = false;

  // Tower attributes (10 total)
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

  // Substation attributes (8 total)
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

  @override
  void initState() {
    super.initState();
   // _attributes = Map.from(widget.markerData.attributes);
  }

  Future<void> _saveAttributes() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final updatedMarker = widget.markerData.copyWith(
        attributes: _attributes,
        timestamp: DateTime.now(),
      );

      await _storageService.updateMarker(updatedMarker);
      widget.onMarkerUpdated();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attributes saved successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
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

  Future<void> _deleteMarker() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Marker'),
        content: Text(
          'Are you sure you want to delete this ${widget.markerData.type} marker?',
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
                await _storageService.deleteMarker(widget.markerData.id);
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
    return widget.markerData.type == 'Tower'
        ? _towerAttributes
        : _substationAttributes;
  }

  @override
  Widget build(BuildContext context) {
    List<String> attributesList = _getAttributesList();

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
              color: widget.markerData.type == 'Tower'
                  ? Colors.red.shade600
                  : Colors.orange.shade600,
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
                    ],
                  ),
                ),
                Icon(
                  widget.markerData.type == 'Tower'
                      ? Icons.electric_bolt
                      : Icons.electrical_services,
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
                    'Total Attributes: ${attributesList.length}',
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

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildAttributeField(
                          attributeName,
                          currentValue,
                          index,
                          attributesList,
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
    // Determine field type based on attribute name
    bool isDropdown = _shouldBeDropdown(attributeName);
    bool isDate = attributeName.toLowerCase().contains('date');

    if (isDropdown) {
      return _buildDropdownField(attributeName, currentValue);
    } else if (isDate) {
      return _buildDateField(attributeName, currentValue);
    } else {
      return _buildTextField(attributeName, currentValue);
    }
  }

  bool _shouldBeDropdown(String attributeName) {
    String lower = attributeName.toLowerCase();
    return lower.contains('status') ||
        lower.contains('condition') ||
        lower.contains('maintenance');
  }

  Widget _buildTextField(String label, String value) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Enter $label',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      onChanged: (newValue) {
        _attributes[label] = newValue;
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
      ),
      items: options.map((option) {
        return DropdownMenuItem(
          value: option,
          child: Text(option),
        );
      }).toList(),
      onChanged: (newValue) {
        if (newValue != null) {
          _attributes[label] = newValue;
        }
      },
    );
  }

  Widget _buildDateField(String label, String value) {
    TextEditingController dateController =
    TextEditingController(text: value);

    return TextFormField(
      controller: dateController,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'YYYY-MM-DD',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        suffixIcon: const Icon(Icons.calendar_today),
      ),
      onTap: () async {
        DateTime? selectedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );

        if (selectedDate != null) {
          String formattedDate =
              '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
          dateController.text = formattedDate;
          _attributes[label] = formattedDate;
        }
      },
      onChanged: (newValue) {
        _attributes[label] = newValue;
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