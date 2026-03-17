import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/marker_data.dart';
import '../services/database_service.dart';

/// ✅ Line Internal Attributes Dialog with offline-only operations
class LineInternalAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const LineInternalAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<LineInternalAttributesDialog> createState() => _LineInternalAttributesDialogState();
}

class _LineInternalAttributesDialogState extends State<LineInternalAttributesDialog> {
  // Controllers for all fields
  late TextEditingController _stationCodeController;
  late TextEditingController _lineIdController;
  late TextEditingController _lineNameController;
  late TextEditingController _assetCodeController;
  late TextEditingController _typeOfConductorController;
  late TextEditingController _inOutServiceController;
  late TextEditingController _ratedKvController;
  late TextEditingController _lengthController;
  late TextEditingController _lengthUnitController;
  late TextEditingController _phaseController;
  late TextEditingController _posRController;
  late TextEditingController _posXController;
  late TextEditingController _posYController;
  late TextEditingController _zeroRController;
  late TextEditingController _zeroXController;
  late TextEditingController _zeroYController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _sourceIdController;

  final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _stationCodeController = TextEditingController(
      text: widget.markerData.attributes?['STATION_CODE'] ?? '',
    );
    _lineIdController = TextEditingController(
      text: widget.markerData.attributes?['LINE_ID'] ?? '',
    );
    _lineNameController = TextEditingController(
      text: widget.markerData.attributes?['LINE_NAME'] ?? '',
    );
    _assetCodeController = TextEditingController(
      text: widget.markerData.attributes?['ASSETCODE'] ?? '',
    );
    _typeOfConductorController = TextEditingController(
      text: widget.markerData.attributes?['TYPE_OF_CONDUCTOR'] ?? '',
    );
    _inOutServiceController = TextEditingController(
      text: widget.markerData.attributes?['INOUTSERVICE'] ?? '',
    );
    _ratedKvController = TextEditingController(
      text: widget.markerData.attributes?['RATED_KV'] ?? '',
    );
    _lengthController = TextEditingController(
      text: widget.markerData.attributes?['LENGTH'] ?? '',
    );
    _lengthUnitController = TextEditingController(
      text: widget.markerData.attributes?['LENGTH_UNIT'] ?? '',
    );
    _phaseController = TextEditingController(
      text: widget.markerData.attributes?['PHASE'] ?? '',
    );
    _posRController = TextEditingController(
      text: widget.markerData.attributes?['POS_R'] ?? '',
    );
    _posXController = TextEditingController(
      text: widget.markerData.attributes?['POS_X'] ?? '',
    );
    _posYController = TextEditingController(
      text: widget.markerData.attributes?['POS_Y'] ?? '',
    );
    _zeroRController = TextEditingController(
      text: widget.markerData.attributes?['ZERO_R'] ?? '',
    );
    _zeroXController = TextEditingController(
      text: widget.markerData.attributes?['ZERO_X'] ?? '',
    );
    _zeroYController = TextEditingController(
      text: widget.markerData.attributes?['ZERO_Y'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DIVISION_CODE'] ?? '',
    );
    _sourceIdController = TextEditingController(
      text: widget.markerData.attributes?['SOURCE_ID'] ?? '',
    );
  }

  /// Validation logic
  String? _validateRequired(String value, String fieldName) {
    if (value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateNumber(String value, String fieldName) {
    if (value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (double.tryParse(value) == null) {
      return '$fieldName must be a valid number';
    }
    return null;
  }

  /// ✅ MODIFIED: Save Line Internal attributes to LOCAL DB ONLY (no API call)
  Future<void> _saveAttributes() async {
    // Validate all required fields
    final errors = <String>[];

    if (_validateRequired(_stationCodeController.text, 'Station Code') != null) {
      errors.add('Station Code is required');
    }
    if (_validateRequired(_lineIdController.text, 'Line ID') != null) {
      errors.add('Line ID is required');
    }
    if (_validateRequired(_lineNameController.text, 'Line Name') != null) {
      errors.add('Line Name is required');
    }
    if (_validateRequired(_assetCodeController.text, 'Asset Code') != null) {
      errors.add('Asset Code is required');
    }
    if (_validateRequired(_ratedKvController.text, 'Rated KV') != null) {
      errors.add('Rated KV is required');
    }
    if (_validateNumber(_lengthController.text, 'Length') != null) {
      errors.add('Length is required and must be a valid number');
    }

    if (errors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errors.join('\n')),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedMarker = MarkerData(
        id: widget.markerData.id,
        type: widget.markerData.type,
        latitude: widget.markerData.latitude,
        longitude: widget.markerData.longitude,
        attributes: {
          'STATION_CODE': _stationCodeController.text,
          'LINE_ID': _lineIdController.text,
          'LINE_NAME': _lineNameController.text,
          'ASSETCODE': _assetCodeController.text,
          'TYPE_OF_CONDUCTOR': _typeOfConductorController.text,
          'INOUTSERVICE': _inOutServiceController.text,
          'RATED_KV': _ratedKvController.text,
          'LENGTH': _lengthController.text,
          'LENGTH_UNIT': _lengthUnitController.text,
          'PHASE': _phaseController.text,
          'POS_R': _posRController.text,
          'POS_X': _posXController.text,
          'POS_Y': _posYController.text,
          'ZERO_R': _zeroRController.text,
          'ZERO_X': _zeroXController.text,
          'ZERO_Y': _zeroYController.text,
          'DIVISION_CODE': _divisionCodeController.text,
          'SOURCE_ID': _sourceIdController.text,
        },
        photos: widget.markerData.photos,
        timestamp: widget.markerData.timestamp,
        isSynced: false, // ✅ Mark as not synced
      );

      // ✅ MODIFIED: Save to LOCAL DB ONLY (no API call)
      await _databaseService.updateMarker(updatedMarker);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Line Internal attributes saved locally\n⏳ Click sync to upload'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        widget.onMarkerUpdated();
        Navigator.pop(context);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error saving attributes: $e');
      }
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
        setState(() => _isLoading = false);
      }
    }
  }

  /// ✅ MODIFIED: Delete Line Internal - LOCAL DB ONLY (no API call)
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Line Internal removed from offline data'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
        widget.onRemove();
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error deleting marker: $e');
      }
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
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Icon(Icons.trending_up, color: Colors.indigo, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Line Internal Details',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              // Basic Information Section
              Text(
                'Basic Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _stationCodeController,
                decoration: InputDecoration(
                  labelText: 'Station Code *',
                  hintText: 'e.g., STN-001',
                  prefixIcon: const Icon(Icons.location_city),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _lineIdController,
                decoration: InputDecoration(
                  labelText: 'Line ID *',
                  hintText: 'e.g., LINE-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _lineNameController,
                decoration: InputDecoration(
                  labelText: 'Line Name *',
                  hintText: 'e.g., Main Transmission Line',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _assetCodeController,
                decoration: InputDecoration(
                  labelText: 'Asset Code *',
                  hintText: 'e.g., AST-001',
                  prefixIcon: const Icon(Icons.qr_code),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Voltage & Rating Section
              Text(
                'Voltage & Rating',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedKvController,
                decoration: InputDecoration(
                  labelText: 'Rated KV *',
                  hintText: 'e.g., 33, 132, 400',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _phaseController,
                decoration: InputDecoration(
                  labelText: 'Phase',
                  hintText: 'e.g., A, B, C or 3-Phase',
                  prefixIcon: const Icon(Icons.electric_bolt),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Physical Details Section
              Text(
                'Physical Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _typeOfConductorController,
                decoration: InputDecoration(
                  labelText: 'Type of Conductor',
                  hintText: 'e.g., ACSR, Copper',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _lengthController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Length *',
                  hintText: 'e.g., 10.5',
                  prefixIcon: const Icon(Icons.straighten),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _lengthUnitController,
                decoration: InputDecoration(
                  labelText: 'Length Unit',
                  hintText: 'e.g., km, m',
                  prefixIcon: const Icon(Icons.cable),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Positive Sequence Impedance Section
              Text(
                'Positive Sequence Impedance (POS)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _posRController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Positive R (Resistance)',
                  hintText: 'e.g., 0.05',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _posXController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Positive X (Reactance)',
                  hintText: 'e.g., 0.15',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _posYController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Positive Y (Susceptance)',
                  hintText: 'e.g., 0.001',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Zero Sequence Impedance Section
              Text(
                'Zero Sequence Impedance (ZERO)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _zeroRController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Zero R (Resistance)',
                  hintText: 'e.g., 0.15',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _zeroXController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Zero X (Reactance)',
                  hintText: 'e.g., 0.45',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _zeroYController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Zero Y (Susceptance)',
                  hintText: 'e.g., 0.003',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Status & Service Section
              Text(
                'Status & Service Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _inOutServiceController,
                decoration: InputDecoration(
                  labelText: 'In/Out of Service',
                  hintText: 'In Service or Out of Service',
                  prefixIcon: const Icon(Icons.power_settings_new),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _divisionCodeController,
                decoration: InputDecoration(
                  labelText: 'Division Code',
                  hintText: 'e.g., DIV-001',
                  prefixIcon: const Icon(Icons.code),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Status info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info, color: Colors.blue, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.markerData.isSynced
                            ? '✅ Synced - Will be synced on next offline update'
                            : '⏳ Pending - Waiting to be synced',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveAttributes,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : const Text('Save'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _deleteMarker,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _stationCodeController.dispose();
    _lineIdController.dispose();
    _lineNameController.dispose();
    _assetCodeController.dispose();
    _typeOfConductorController.dispose();
    _inOutServiceController.dispose();
    _ratedKvController.dispose();
    _lengthController.dispose();
    _lengthUnitController.dispose();
    _phaseController.dispose();
    _posRController.dispose();
    _posXController.dispose();
    _posYController.dispose();
    _zeroRController.dispose();
    _zeroXController.dispose();
    _zeroYController.dispose();
    _divisionCodeController.dispose();
    _sourceIdController.dispose();
    super.dispose();
  }
}