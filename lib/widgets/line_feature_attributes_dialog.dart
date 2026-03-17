import 'package:flutter/material.dart';
import '../models/marker_data.dart';
import '../services/database_service.dart';

class LineFeatureAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const LineFeatureAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<LineFeatureAttributesDialog> createState() =>
      _LineFeatureAttributesDialogState();
}

class _LineFeatureAttributesDialogState extends State<LineFeatureAttributesDialog> {
  late DatabaseService _databaseService;
  late Map<String, String> _attributes;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _databaseService = DatabaseService();
   // _attributes = Map.from(widget.markerData.attributes);
  }

  Future<void> _saveAttributes() async {
    try {
      final updatedMarker = widget.markerData.copyWith(
        attributes: _attributes,
      );

      await _databaseService.updateMarker(updatedMarker);
      widget.onMarkerUpdated();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Attributes saved'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            widget.markerData.type == 'Line_Internal' ? Icons.cable : Icons.route,
            color: widget.markerData.type == 'Line_Internal'
                ? Colors.cyan
                : Colors.teal,
          ),
          const SizedBox(width: 8),
          Text('${widget.markerData.type} Details'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: widget.markerData.isSynced ? Colors.green : Colors.orange,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                widget.markerData.isSynced ? '✅ Synced' : '⏳ Pending Sync',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Feature ID
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Feature ID', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  Text(widget.markerData.id, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Route information
            Text(
              'Route Information',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (widget.markerData.polylinePoints != null &&
                widget.markerData.polylinePoints!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📍 Points: ${widget.markerData.polylinePoints!.length}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Start: ${widget.markerData.polylinePoints!.first.latitude.toStringAsFixed(6)}, ${widget.markerData.polylinePoints!.first.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        Text(
                          'End: ${widget.markerData.polylinePoints!.last.latitude.toStringAsFixed(6)}, ${widget.markerData.polylinePoints!.last.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),

            // Attributes section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Attributes',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isEditing = !_isEditing;
                    });
                  },
                  child: Text(
                    _isEditing ? 'Done' : 'Edit',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_attributes.isEmpty)
              Text(
                'No attributes yet',
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              )
            else if (_isEditing)
              Column(
                children: [
                  ..._attributes.entries.map((entry) {
                    final controller = TextEditingController(text: entry.value);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(entry.key, style: const TextStyle(fontSize: 12)),
                          ),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: controller,
                              onChanged: (value) {
                                _attributes[entry.key] = value;
                              },
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.all(8),
                                isDense: true,
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _attributes.entries
                    .map((e) => Text(
                  '${e.key}: ${e.value}',
                  style: const TextStyle(fontSize: 12),
                ))
                    .toList(),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        if (_isEditing)
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: _saveAttributes,
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            Navigator.pop(context);
            widget.onRemove();
          },
          child: const Text('Delete', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}