import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/marker_data.dart';
import '../services/database_service.dart';
import '../services/picklist_service.dart';

/// ✅ Substation Attributes Dialog with offline DB dropdowns and photo capture
class SubstationAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const SubstationAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<SubstationAttributesDialog> createState() =>
      _SubstationAttributesDialogState();
}

class _SubstationAttributesDialogState
    extends State<SubstationAttributesDialog> {
  // Controllers for all text fields
  late TextEditingController _departmentCodeController;
  late TextEditingController _substationCodeController;
  late TextEditingController _substationNameController;
  late TextEditingController _capacityController;
  late TextEditingController _divisionController;
  late TextEditingController _circleController;
  late TextEditingController _zoneController;
  late TextEditingController _areaInSQMeterController;
  late TextEditingController _divisionCodeController;

  // Dropdown VID values
  late String? _voltageClass;
  late String? _ownership;
  late String? _substationCategory;

  // ✅ Store display values immediately when dropdown is selected
  late final Map<String, String> _dropdownDisplayValues = {
    'VOLTAGE_CLASS': '',
    'OWNERSHIP': '',
    'SUBSTATION CATEGORY': '',
  };

  // ✅ Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _substationPhotos = [];
  bool _isLoadingPhotos = false;

  final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = false;

  // ✅ Picklist service and dropdown items
  final PickListService _picklistService = PickListService();
  Map<String, List<DropdownMenuItem<String?>>> _dropdownItems = {};
  Map<String, Map<String, String>> _vidToValueMaps = {};
  bool _isLoadingDropdowns = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeDropdowns();
    _loadExistingPhotos();
    _loadPickListOptions();
  }

  void _initializeControllers() {
    _departmentCodeController = TextEditingController(
      text: widget.markerData.attributes?['DepartmentCode'] ?? '',
    );
    _substationCodeController = TextEditingController(
      text: widget.markerData.attributes?['SubstationCode'] ?? '',
    );
    _substationNameController = TextEditingController(
      text: widget.markerData.attributes?['SubstationName'] ?? '',
    );
    _capacityController = TextEditingController(
      text: widget.markerData.attributes?['Capacity'] ?? '',
    );
    _divisionController = TextEditingController(
      text: widget.markerData.attributes?['Division'] ?? '',
    );
    _circleController = TextEditingController(
      text: widget.markerData.attributes?['Circle'] ?? '',
    );
    _zoneController = TextEditingController(
      text: widget.markerData.attributes?['Zone'] ?? '',
    );
    _areaInSQMeterController = TextEditingController(
      text: widget.markerData.attributes?['AreaInSQMeter'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DivisionCode'] ?? '',
    );
  }

  void _initializeDropdowns() {
    _voltageClass = null;
    _ownership = null;
    _substationCategory = null;
  }

  /// ✅ Load existing photos from marker data
  void _loadExistingPhotos() {
    if (widget.markerData.photos != null &&
        widget.markerData.photos!.isNotEmpty) {
      try {
        final base64Photos = widget.markerData.photos!;

        if (kDebugMode) {
          print('📸 Loading ${base64Photos.length} photos from DB...');
        }

        setState(() {
          _substationPhotos = base64Photos.map((photoMap) {
            final base64Data = photoMap is Map
                ? photoMap['base64Data'] as String?
                : null;
            final fileType = photoMap is Map
                ? (photoMap['fileType'] as String? ?? 'jpg')
                : 'jpg';

            if (base64Data == null || base64Data.isEmpty) {
              return null;
            }

            try {
              final bytes = base64Decode(base64Data);
              final tempFile = File(
                  '${Directory.systemTemp.path}/temp_substation_${DateTime.now().millisecondsSinceEpoch}.$fileType');
              tempFile.writeAsBytesSync(bytes);
              return tempFile;
            } catch (e) {
              if (kDebugMode) {
                print('⚠️ Error creating temp file: $e');
              }
              return null;
            }
          }).whereType<File>().toList();
        });

        if (kDebugMode) {
          print('✅ Loaded ${_substationPhotos.length} photos from Base64');
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Error loading photos: $e');
        }
      }
    }
  }

  /// Convert single file to Base64 string
  Future<String> _fileToBase64(File file) async {
    try {
      final bytes = await file.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error converting file to Base64: $e');
      }
      return '';
    }
  }

  /// Get file extension
  String _getFileExtension(String filePath) {
    final ext = filePath.split('.').last.toLowerCase();
    return ext == 'jpg' || ext == 'jpeg' ? 'jpg' : ext;
  }

  /// Convert all photos to Base64 format
  Future<List<Map<String, dynamic>>> _convertPhotosToBase64() async {
    final List<Map<String, dynamic>> photoDataList = [];

    for (int i = 0; i < _substationPhotos.length; i++) {
      final file = _substationPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_substationPhotos.length}...');
      }
      final base64String = await _fileToBase64(file);

      if (base64String.isEmpty) {
        if (kDebugMode) {
          print('⚠️ Skipped empty photo at index $i');
        }
        continue;
      }

      photoDataList.add({
        'base64Data': base64String,
        'fileType': _getFileExtension(file.path),
        'fileSize': fileSize,
        'originalFileName': file.path.split('/').last,
        'sequence': i + 1,
      });

      if (kDebugMode) {
        print(
            '✅ Photo ${i + 1} converted: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB');
      }
    }

    return photoDataList;
  }

  /// ✅ Load picklist options from OFFLINE DATABASE ONLY
  Future<void> _loadPickListOptions() async {
    try {
      setState(() => _isLoadingDropdowns = true);
      if (kDebugMode) {
        print('📦 Loading picklist options from OFFLINE DB for Substation...');
      }

      final fields = {
        'VOLTAGE_CLASS': 'VOLTAGE_CLASS',
        'OWNERSHIP': 'OWNERSHIP',
        'SUBSTATION CATEGORY': 'SUBSTATION CATEGORY',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems = await _picklistService
              .getDropdownMenuItems('INNER_BOUNDARY', field);
          items[field] = fieldItems;

          final vidMap =
          await _picklistService.getVidToValueMap('INNER_BOUNDARY', field);
          vidMaps[field] = vidMap;

          if (kDebugMode) {
            print('✅ Loaded $field: ${fieldItems.length} items from offline DB');
          }

          if (kDebugMode) {
            print('   VID → Display mapping for $field:');
          }
          vidMap.forEach((vid, display) {
            if (kDebugMode) {
              print('     VID=$vid → Display=$display');
            }
          });
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Error loading $field from offline DB: $e');
          }
          items[field] = [];
          vidMaps[field] = {};
        }
      }

      if (mounted) {
        setState(() {
          _dropdownItems = items;
          _vidToValueMaps = vidMaps;
          _isLoadingDropdowns = false;
          _restoreSavedDropdownValues();
        });
      }

      if (kDebugMode) {
        print('✅ All picklist options loaded from offline DB for Substation');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error loading picklist options: $e');
      }
      if (mounted) {
        setState(() => _isLoadingDropdowns = false);
      }
    }
  }

  // ✅ FIXED: Convert display text → VID (same as Tower)
  String? _getVidFromDisplayValue(String fieldName, String? displayValue) {
    if (displayValue == null || displayValue.isEmpty) return null;

    final vidMap = _vidToValueMaps[fieldName] ?? {};

    if (kDebugMode) {
      print('🔍 Looking up: $fieldName = "$displayValue"');
    }
    if (kDebugMode) {
      print('   Available VIDs: ${vidMap.keys.toList()}');
    }

    for (var entry in vidMap.entries) {
      if (entry.value == displayValue) {
        if (kDebugMode) {
          print('   ✅ Found: VID = ${entry.key}');
        }
        return entry.key;
      }
    }

    if (kDebugMode) {
      print('   ❌ Not found');
    }
    return null;
  }

  /// ✅ FIXED: Restore saved values using VID lookup (same as Tower)
  void _restoreSavedDropdownValues() {
    if (kDebugMode) {
      print('🔄 Restoring saved dropdown values...');
    }

    final savedVoltageClass = widget.markerData.attributes?['VoltageClass'];
    final savedOwnership = widget.markerData.attributes?['Ownership'];
    final savedSubstationCategory =
    widget.markerData.attributes?['SubstationCategory'];

    if (kDebugMode) {
      print('📥 Saved display values:');
    }
    if (kDebugMode) {
      print('   VOLTAGE_CLASS: "$savedVoltageClass"');
    }
    if (kDebugMode) {
      print('   OWNERSHIP: "$savedOwnership"');
    }
    if (kDebugMode) {
      print('   SUBSTATION CATEGORY: "$savedSubstationCategory"');
    }

    // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching (same as Tower)
    _voltageClass = _getVidFromDisplayValue('VOLTAGE_CLASS', savedVoltageClass);
    _ownership = _getVidFromDisplayValue('OWNERSHIP', savedOwnership);
    _substationCategory =
        _getVidFromDisplayValue('SUBSTATION CATEGORY', savedSubstationCategory);

    if (kDebugMode) {
      print('✅ Restored VIDs:');
    }
    if (kDebugMode) {
      print('   _voltageClass = $_voltageClass');
    }
    if (kDebugMode) {
      print('   _ownership = $_ownership');
    }
    if (kDebugMode) {
      print('   _substationCategory = $_substationCategory');
    }

    // ✅ Restore display values for reference (used when saving)
    _dropdownDisplayValues['VOLTAGE_CLASS'] = savedVoltageClass ?? '';
    _dropdownDisplayValues['OWNERSHIP'] = savedOwnership ?? '';
    _dropdownDisplayValues['SUBSTATION CATEGORY'] =
        savedSubstationCategory ?? '';

    if (kDebugMode) {
      print('📝 Display values for reference:');
    }
    _dropdownDisplayValues.forEach((key, value) {
      if (kDebugMode) {
        print('   $key: "$value"');
      }
    });

    if (kDebugMode) {
      print('✅ Restoration complete');
    }
  }

  String _getDisplayValue(String fieldName, String? vid) {
    if (vid == null || vid.isEmpty) {
      if (kDebugMode) {
        print('⚠️ _getDisplayValue($fieldName, null/empty) → returning empty');
      }
      return '';
    }

    final vidMap = _vidToValueMaps[fieldName] ?? {};

    if (kDebugMode) {
      print('🔍 _getDisplayValue($fieldName, "$vid"):');
    }
    if (kDebugMode) {
      print('   vidMap keys: ${vidMap.keys.toList()}');
    }
    if (kDebugMode) {
      print('   vidMap value for "$vid": ${vidMap[vid]}');
    }

    final result = vidMap[vid] ?? vid;
    if (kDebugMode) {
      print('   Returning: "$result"');
    }

    return result;
  }

  /// ✅ Capture photo from camera
  Future<void> _capturePhotoFromCamera() async {
    try {
      setState(() => _isLoadingPhotos = true);
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo != null) {
        final persistentPath =
        await _copyPhotoToPersistentStorage(File(photo.path));
        setState(() {
          _substationPhotos.add(File(persistentPath));
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Photo saved'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingPhotos = false);
      }
    }
  }

  /// ✅ Pick photos from gallery
  Future<void> _pickPhotosFromGallery() async {
    try {
      setState(() => _isLoadingPhotos = true);
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        final persistentPhotos = <File>[];
        for (var image in images) {
          final persistentPath =
          await _copyPhotoToPersistentStorage(File(image.path));
          if (kDebugMode) {
            print('  ✅ Saved: $persistentPath');
          }
          persistentPhotos.add(File(persistentPath));
        }

        setState(() {
          _substationPhotos.addAll(persistentPhotos);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${images.length} photo(s) saved'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingPhotos = false);
      }
    }
  }

  /// ✅ Remove a specific photo
  void _removePhoto(int index) {
    setState(() {
      _substationPhotos.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo removed'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 1),
      ),
    );
  }

  /// ✅ Copy photo to persistent storage
  Future<String> _copyPhotoToPersistentStorage(File photoFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'substation_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(appDir.path, fileName);
      final savedFile = await photoFile.copy(savedPath);
      return savedFile.path;
    } catch (e) {
      return photoFile.path;
    }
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
    final number = double.parse(value);
    if (number <= 0) {
      return '$fieldName must be greater than 0';
    }
    return null;
  }

  /// ✅ Save substation attributes to LOCAL DB ONLY
  Future<void> _saveAttributes() async {
    // Validate all required fields
    final errors = <String>[];

    if (_validateRequired(
        _departmentCodeController.text, 'Department Code') !=
        null) {
      errors.add('Department Code is required');
    }
    if (_validateRequired(
        _substationCodeController.text, 'Substation Code') !=
        null) {
      errors.add('Substation Code is required');
    }
    if (_validateRequired(
        _substationNameController.text, 'Substation Name') !=
        null) {
      errors.add('Substation Name is required');
    }
    if (_validateNumber(_capacityController.text, 'Capacity') != null) {
      errors.add('Capacity is required and must be a valid number > 0');
    }
    if (_validateRequired(_divisionController.text, 'Division') != null) {
      errors.add('Division is required');
    }
    if (_validateRequired(_circleController.text, 'Circle') != null) {
      errors.add('Circle is required');
    }
    if (_validateRequired(_zoneController.text, 'Zone') != null) {
      errors.add('Zone is required');
    }
    if (_validateNumber(
        _areaInSQMeterController.text, 'Area In SQ Meter') !=
        null) {
      errors.add(
          'Area In SQ Meter is required and must be a valid number > 0');
    }
    if (_validateRequired(
        _divisionCodeController.text, 'Division Code') !=
        null) {
      errors.add('Division Code is required');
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
      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('═════════════════════════════════════════');
      }
      if (kDebugMode) {
        print('💾 SAVING SUBSTATION ATTRIBUTES');
      }
      if (kDebugMode) {
        print('═════════════════════════════════════════');
      }

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('🔍 Dropdown display values:');
      }
      _dropdownDisplayValues.forEach((key, value) {
        if (kDebugMode) {
          print('   $key = "$value"');
        }
      });

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print(
            '🔄 Converting ${_substationPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      final attributes = {
        'DepartmentCode': _departmentCodeController.text,
        'SubstationCode': _substationCodeController.text,
        'SubstationName': _substationNameController.text,
        'Capacity': _capacityController.text,

        // ✅ Use DISPLAY VALUES (not VID)
        'VoltageClass': _dropdownDisplayValues['VOLTAGE_CLASS'] ?? '',
        'Ownership': _dropdownDisplayValues['OWNERSHIP'] ?? '',
        'SubstationCategory':
        _dropdownDisplayValues['SUBSTATION CATEGORY'] ?? '',

        'Division': _divisionController.text,
        'Circle': _circleController.text,
        'Zone': _zoneController.text,
        'AreaInSQMeter': _areaInSQMeterController.text,
        'DivisionCode': _divisionCodeController.text,
      };

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('✅ Final attributes to be saved:');
      }
      attributes.forEach((key, value) {
        if (key.contains('Voltage') ||
            key.contains('Ownership') ||
            key.contains('Category')) {
          if (kDebugMode) {
            print('   $key = "$value"');
          }
        }
      });

      final updatedMarker = MarkerData(
        id: widget.markerData.id,
        type: widget.markerData.type,
        latitude: widget.markerData.latitude,
        longitude: widget.markerData.longitude,
        attributes: attributes,
        polylinePoints: widget.markerData.polylinePoints,
        photos: photoDataList,
        timestamp: widget.markerData.timestamp,
        isSynced: false,
      );

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('💾 Saving to database...');
      }
      await _databaseService.updateMarker(updatedMarker);

      if (kDebugMode) {
        print('✅ Successfully saved to database!');
      }
      if (kDebugMode) {
        print('═════════════════════════════════════════');
      }
      if (kDebugMode) {
        print('');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                '✅ Substation attributes saved locally\n⏳ Click sync to upload'),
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
      if (kDebugMode) {
        print('❌ Stack trace: ${e.toString()}');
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

  /// ✅ Delete substation
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Substation removed from offline data'),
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
                  const Icon(Icons.electrical_services,
                      color: Colors.orange, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Substation Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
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

              // Identification Section
              Text(
                'Identification',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // Department Code
              TextField(
                controller: _departmentCodeController,
                decoration: InputDecoration(
                  labelText: 'Department Code *',
                  hintText: 'e.g., DEPT-001',
                  prefixIcon: const Icon(Icons.business),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Substation Code
              TextField(
                controller: _substationCodeController,
                decoration: InputDecoration(
                  labelText: 'Substation Code *',
                  hintText: 'e.g., SUB-001',
                  prefixIcon: const Icon(Icons.code),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Substation Name
              TextField(
                controller: _substationNameController,
                decoration: InputDecoration(
                  labelText: 'Substation Name *',
                  hintText: 'e.g., Main Substation',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Division Code
              TextField(
                controller: _divisionCodeController,
                decoration: InputDecoration(
                  labelText: 'Division Code *',
                  hintText: 'e.g., DIV-001',
                  prefixIcon: const Icon(Icons.folder_special),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Location Section
              Text(
                'Location & Administrative',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // Division
              TextField(
                controller: _divisionController,
                decoration: InputDecoration(
                  labelText: 'Division *',
                  hintText: 'e.g., North Division',
                  prefixIcon: const Icon(Icons.map),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Circle
              TextField(
                controller: _circleController,
                decoration: InputDecoration(
                  labelText: 'Circle *',
                  hintText: 'e.g., Urban Circle',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Zone
              TextField(
                controller: _zoneController,
                decoration: InputDecoration(
                  labelText: 'Zone *',
                  hintText: 'e.g., Zone-A',
                  prefixIcon: const Icon(Icons.public),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Technical Section
              Text(
                'Technical Specifications',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // ✅ VOLTAGE_CLASS Dropdown
              if (_isLoadingDropdowns)
                const Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                DropdownButtonFormField<String?>(
                  value: _voltageClass,
                  decoration: InputDecoration(
                    labelText: 'Voltage Class *',
                    hintText: 'Select voltage class',
                    prefixIcon: const Icon(Icons.flash_on),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: _dropdownItems['VOLTAGE_CLASS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('VOLTAGE_CLASS', value);
                      setState(() {
                        _voltageClass = value;
                        _dropdownDisplayValues['VOLTAGE_CLASS'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ VOLTAGE_CLASS: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 12),

              // Capacity
              TextField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9.]'),
                  ),
                ],
                decoration: InputDecoration(
                  labelText: 'Capacity *',
                  hintText: 'e.g., 100',
                  prefixIcon: const Icon(Icons.show_chart),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Area in SQ Meter
              TextField(
                controller: _areaInSQMeterController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9.]'),
                  ),
                ],
                decoration: InputDecoration(
                  labelText: 'Area in SQ Meter *',
                  hintText: 'e.g., 1000',
                  prefixIcon: const Icon(Icons.square_foot),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ OWNERSHIP Dropdown
              if (_isLoadingDropdowns)
                const Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                DropdownButtonFormField<String?>(
                  value: _ownership,
                  decoration: InputDecoration(
                    labelText: 'Ownership *',
                    hintText: 'Select ownership',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: _dropdownItems['OWNERSHIP'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('OWNERSHIP', value);
                      setState(() {
                        _ownership = value;
                        _dropdownDisplayValues['OWNERSHIP'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ OWNERSHIP: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 12),

              // ✅ SUBSTATION CATEGORY Dropdown
              if (_isLoadingDropdowns)
                const Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                DropdownButtonFormField<String?>(
                  value: _substationCategory,
                  decoration: InputDecoration(
                    labelText: 'Substation Category *',
                    hintText: 'Select category',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: _dropdownItems['SUBSTATION CATEGORY'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('SUBSTATION CATEGORY', value);
                      setState(() {
                        _substationCategory = value;
                        _dropdownDisplayValues['SUBSTATION CATEGORY'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ SUBSTATION CATEGORY: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 20),

              // ✅ Photo Section
              Text(
                'Substation Photos',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // Photo action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed:
                    _isLoadingPhotos ? null : _capturePhotoFromCamera,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Capture'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed:
                    _isLoadingPhotos ? null : _pickPhotosFromGallery,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Photo count indicator
              Container(
                padding:
                const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.image, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '📸 ${_substationPhotos.length} photo(s) attached',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Photo grid display
              if (_substationPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _substationPhotos.length,
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _substationPhotos[index],
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Delete button
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removePhoto(index),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(4),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 20),

              // Polygon Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Polygon Information',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Points: ${widget.markerData.polylinePoints?.length ?? 0}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'ID: ${widget.markerData.id}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'Status: ${widget.markerData.isSynced ? "✅ Synced" : "⏳ Pending Sync"}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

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
              const SizedBox(height: 16),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveAttributes,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white),
                      ),
                    )
                        : const Text('Save'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _deleteMarker,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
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
    _departmentCodeController.dispose();
    _substationCodeController.dispose();
    _substationNameController.dispose();
    _capacityController.dispose();
    _divisionController.dispose();
    _circleController.dispose();
    _zoneController.dispose();
    _areaInSQMeterController.dispose();
    _divisionCodeController.dispose();
    super.dispose();
  }
}