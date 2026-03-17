import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/marker_data.dart';
import '../services/database_service.dart';
import 'package:path/path.dart' as path;
import '../services/picklist_service.dart';

/// ✅ Enhanced BusBar Attributes Dialog - Dropdowns from OFFLINE DB ONLY
class BusBarAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const BusBarAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<BusBarAttributesDialog> createState() => _BusBarAttributesDialogState();
}

class _BusBarAttributesDialogState extends State<BusBarAttributesDialog> {
  // Controllers for all fields
  late TextEditingController _stationCodeController;
  late TextEditingController _busNameController;
  late TextEditingController _busIdController;
  late TextEditingController _assetCodeController;
  late TextEditingController _nominalKvController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _sourceIdController;
  late TextEditingController _busTypeController;
  late TextEditingController _inoutServiceController;
  late TextEditingController _busSwitchingSchemeController;

  // Dropdown VID values
  late String? _voltageClass;
  late String? _busType;
  late String? _inoutService;
  late String? _busSwitchingScheme;

  // ✅ Store display values immediately when dropdown is selected
  late final Map<String, String> _dropdownDisplayValues = {
    'VOLTAGE_CLASS': '',
    'BUS_TYPE': '',
    'INOUTSERVICE': '',
    'BUSSWITCHINGSCHEME': '',
  };

  // ✅ Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _busbarPhotos = [];
  bool _isLoadingPhotos = false;

  final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = false;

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

  /// ✅ Load picklist options from OFFLINE DATABASE ONLY
  Future<void> _loadPickListOptions() async {
    try {
      setState(() => _isLoadingDropdowns = true);
      if (kDebugMode) {
        print('📦 Loading picklist options from OFFLINE DB for BUSBAR...');
      }

      final fields = {
        'VOLTAGE_CLASS': 'VOLTAGE_CLASS',
        'BUS_TYPE': 'BUS_TYPE',
        'INOUTSERVICE': 'INOUTSERVICE',
        'BUSSWITCHINGSCHEME': 'BUSSWITCHINGSCHEME',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems =
          await _picklistService.getDropdownMenuItems('BUSBAR', field);
          items[field] = fieldItems;

          final vidMap =
          await _picklistService.getVidToValueMap('BUSBAR', field);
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
        print('✅ All picklist options loaded from offline DB');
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

    final savedVoltageClass = widget.markerData.attributes?['VOLTAGE_CLASS'];
    final savedBusType = widget.markerData.attributes?['BUS_TYPE'];
    final savedInoutService = widget.markerData.attributes?['INOUTSERVICE'];
    final savedBusSwitchingScheme =
    widget.markerData.attributes?['BUSSWITCHINGSCHEME'];

    if (kDebugMode) {
      print('📥 Saved display values:');
    }
    if (kDebugMode) {
      print('   VOLTAGE_CLASS: "$savedVoltageClass"');
    }
    if (kDebugMode) {
      print('   BUS_TYPE: "$savedBusType"');
    }
    if (kDebugMode) {
      print('   INOUTSERVICE: "$savedInoutService"');
    }
    if (kDebugMode) {
      print('   BUSSWITCHINGSCHEME: "$savedBusSwitchingScheme"');
    }

    // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching (same as Tower)
    _voltageClass = _getVidFromDisplayValue('VOLTAGE_CLASS', savedVoltageClass);
    _busType = _getVidFromDisplayValue('BUS_TYPE', savedBusType);
    _inoutService = _getVidFromDisplayValue('INOUTSERVICE', savedInoutService);
    _busSwitchingScheme =
        _getVidFromDisplayValue('BUSSWITCHINGSCHEME', savedBusSwitchingScheme);

    if (kDebugMode) {
      print('✅ Restored VIDs:');
    }
    if (kDebugMode) {
      print('   _voltageClass = $_voltageClass');
    }
    if (kDebugMode) {
      print('   _busType = $_busType');
    }
    if (kDebugMode) {
      print('   _inoutService = $_inoutService');
    }
    if (kDebugMode) {
      print('   _busSwitchingScheme = $_busSwitchingScheme');
    }

    // ✅ Restore display values for reference (used when saving)
    _dropdownDisplayValues['VOLTAGE_CLASS'] = savedVoltageClass ?? '';
    _dropdownDisplayValues['BUS_TYPE'] = savedBusType ?? '';
    _dropdownDisplayValues['INOUTSERVICE'] = savedInoutService ?? '';
    _dropdownDisplayValues['BUSSWITCHINGSCHEME'] = savedBusSwitchingScheme ?? '';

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

  void _initializeControllers() {
    _stationCodeController = TextEditingController(
      text: widget.markerData.attributes?['STATION_CODE'] ?? '',
    );
    _busNameController = TextEditingController(
      text: widget.markerData.attributes?['BUS_NAME'] ?? '',
    );
    _busIdController = TextEditingController(
      text: widget.markerData.attributes?['BUS_ID'] ?? '',
    );
    _assetCodeController = TextEditingController(
      text: widget.markerData.attributes?['ASSETCODE'] ?? '',
    );
    _nominalKvController = TextEditingController(
      text: widget.markerData.attributes?['NOMINAL_KV'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DIVISION_CODE'] ?? '',
    );
    _sourceIdController = TextEditingController(
      text: widget.markerData.attributes?['SOURCE_ID'] ?? '',
    );
    _busTypeController = TextEditingController(
      text: widget.markerData.attributes?['BUS_TYPE'] ?? '',
    );
    _inoutServiceController = TextEditingController(
      text: widget.markerData.attributes?['INOUTSERVICE'] ?? '',
    );
    _busSwitchingSchemeController = TextEditingController(
      text: widget.markerData.attributes?['BUSSWITCHINGSCHEME'] ?? '',
    );
  }

  void _initializeDropdowns() {
    _voltageClass = null;
    _busType = null;
    _inoutService = null;
    _busSwitchingScheme = null;
  }

  /// Load existing photos from marker data (Base64 format)
  void _loadExistingPhotos() {
    if (widget.markerData.photos.isNotEmpty) {
      try {
        final base64Photos = widget.markerData.photos;

        if (kDebugMode) {
          print('📸 Loading ${base64Photos.length} photos from DB...');
        }

        setState(() {
          _busbarPhotos = base64Photos.map((photoMap) {
            final base64Data = photoMap['base64Data'] as String?;
            final fileType = photoMap['fileType'] as String? ?? 'jpg';

            if (base64Data == null || base64Data.isEmpty) {
              return null;
            }

            try {
              final bytes = base64Decode(base64Data);
              final tempFile = File(
                  '${Directory.systemTemp.path}/temp_busbar_${DateTime.now().millisecondsSinceEpoch}.$fileType');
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
          print('✅ Loaded ${_busbarPhotos.length} photos from Base64');
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Error loading photos: $e');
        }
      }
    }
  }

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
          _busbarPhotos.add(File(persistentPath));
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

  /// Pick photos from gallery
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
          _busbarPhotos.addAll(persistentPhotos);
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

  /// Remove a specific photo
  void _removePhoto(int index) {
    setState(() {
      _busbarPhotos.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo removed'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 1),
      ),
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

    for (int i = 0; i < _busbarPhotos.length; i++) {
      final file = _busbarPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_busbarPhotos.length}...');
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

  /// ✅ Save BusBar attributes to LOCAL DB ONLY
  Future<void> _saveAttributes() async {
    final errors = <String>[];

    if (_validateRequired(_stationCodeController.text, 'Station Code') !=
        null) {
      errors.add('Station Code is required');
    }
    if (_validateRequired(_busNameController.text, 'Bus Name') != null) {
      errors.add('Bus Name is required');
    }
    if (_validateRequired(_busIdController.text, 'Bus ID') != null) {
      errors.add('Bus ID is required');
    }
    if (_validateRequired(_assetCodeController.text, 'Asset Code') != null) {
      errors.add('Asset Code is required');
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
        print('💾 SAVING BUSBAR ATTRIBUTES');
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
        print('🔄 Converting ${_busbarPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      final attributes = {
        'STATION_CODE': _stationCodeController.text,
        'BUS_NAME': _busNameController.text,
        'BUS_ID': _busIdController.text,

        // ✅ Use DISPLAY VALUES (not VID)
        'VOLTAGE_CLASS': _dropdownDisplayValues['VOLTAGE_CLASS'] ?? '',
        'BUS_TYPE': _dropdownDisplayValues['BUS_TYPE'] ?? '',
        'INOUTSERVICE': _dropdownDisplayValues['INOUTSERVICE'] ?? '',
        'BUSSWITCHINGSCHEME':
        _dropdownDisplayValues['BUSSWITCHINGSCHEME'] ?? '',

        'ASSETCODE': _assetCodeController.text,
        'NOMINAL_KV': _nominalKvController.text,
        'DIVISION_CODE': _divisionCodeController.text,
        'SOURCE_ID': _sourceIdController.text,
      };

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('✅ Final attributes to be saved:');
      }
      attributes.forEach((key, value) {
        if (key.contains('VOLTAGE') ||
            key.contains('BUS') ||
            key.contains('INOUT') ||
            key.contains('SWITCHING')) {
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
        photos: photoDataList,
        timestamp: widget.markerData.timestamp,
        isSynced: false,
        polylinePoints: widget.markerData.polylinePoints,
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
                '✅ BusBar attributes saved locally\n⏳ Click sync to upload'),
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

  /// Copy photo to persistent storage
  Future<String> _copyPhotoToPersistentStorage(File photoFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'busbar_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(appDir.path, fileName);
      final savedFile = await photoFile.copy(savedPath);
      return savedFile.path;
    } catch (e) {
      return photoFile.path;
    }
  }

  /// Delete BusBar marker
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ BusBar removed from offline data'),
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
                  const Icon(Icons.cable, color: Colors.teal, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'BusBar Details',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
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

              // Route Information Section (for polyline)
              if (widget.markerData.polylinePoints != null &&
                  widget.markerData.polylinePoints!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📍 Route Information',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[900],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Points: ${widget.markerData.polylinePoints!.length}',
                            style: const TextStyle(fontSize: 12),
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
                    const SizedBox(height: 16),
                  ],
                ),

              // Sync Status Section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.markerData.isSynced
                      ? Colors.green[50]
                      : Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.markerData.isSynced
                        ? Colors.green
                        : Colors.orange,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.markerData.isSynced
                          ? Icons.check_circle
                          : Icons.schedule,
                      color: widget.markerData.isSynced
                          ? Colors.green
                          : Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.markerData.isSynced
                            ? '✅ Synced - Will be synced on next offline update'
                            : '⏳ Pending - Waiting to be synced',
                        style: TextStyle(
                          fontSize: 12,
                          color: widget.markerData.isSynced
                              ? Colors.green[700]
                              : Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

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
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _busNameController,
                decoration: InputDecoration(
                  labelText: 'Bus Name *',
                  hintText: 'e.g., Main Bus Bar',
                  prefixIcon: const Icon(Icons.cable),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _busIdController,
                decoration: InputDecoration(
                  labelText: 'Bus ID *',
                  hintText: 'e.g., BUS-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ Voltage Class Dropdown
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

              TextField(
                controller: _assetCodeController,
                decoration: InputDecoration(
                  labelText: 'Asset Code *',
                  hintText: 'e.g., AST-001',
                  prefixIcon: const Icon(Icons.qr_code),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Configuration Section
              Text(
                'Configuration',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // ✅ Bus Type Dropdown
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
                  value: _busType,
                  decoration: InputDecoration(
                    labelText: 'Bus Type',
                    hintText: 'Select bus type',
                    prefixIcon: const Icon(Icons.settings),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['BUS_TYPE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('BUS_TYPE', value);
                      setState(() {
                        _busType = value;
                        _dropdownDisplayValues['BUS_TYPE'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ BUS_TYPE: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              TextField(
                controller: _nominalKvController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal KV',
                  hintText: 'e.g., 11, 33, 132',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ In/Out Service Dropdown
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
                  value: _inoutService,
                  decoration: InputDecoration(
                    labelText: 'In/Out Service',
                    hintText: 'Select service status',
                    prefixIcon: const Icon(Icons.power_settings_new),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['INOUTSERVICE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('INOUTSERVICE', value);
                      setState(() {
                        _inoutService = value;
                        _dropdownDisplayValues['INOUTSERVICE'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ INOUTSERVICE: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ Bus Switching Scheme Dropdown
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
                  value: _busSwitchingScheme,
                  decoration: InputDecoration(
                    labelText: 'Bus Switching Scheme',
                    hintText: 'Select switching scheme',
                    prefixIcon: const Icon(Icons.hub),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['BUSSWITCHINGSCHEME'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('BUSSWITCHINGSCHEME', value);
                      setState(() {
                        _busSwitchingScheme = value;
                        _dropdownDisplayValues['BUSSWITCHINGSCHEME'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ BUSSWITCHINGSCHEME: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 20),

              // Additional Information Section
              Text(
                'Additional Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _divisionCodeController,
                decoration: InputDecoration(
                  labelText: 'Division Code',
                  hintText: 'e.g., DIV-001',
                  prefixIcon: const Icon(Icons.code),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _sourceIdController,
                decoration: InputDecoration(
                  labelText: 'Source ID',
                  hintText: 'e.g., SRC-001',
                  prefixIcon: const Icon(Icons.source),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // ✅ Photo Section
              Text(
                'BusBar Photos',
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
                      '📸 ${_busbarPhotos.length} photo(s) attached',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Photo grid display
              if (_busbarPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _busbarPhotos.length,
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border:
                            Border.all(color: Colors.grey[300]!),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _busbarPhotos[index],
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

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveAttributes,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green),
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
                        backgroundColor: Colors.red),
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
    _busNameController.dispose();
    _busIdController.dispose();
    _assetCodeController.dispose();
    _nominalKvController.dispose();
    _divisionCodeController.dispose();
    _sourceIdController.dispose();
    _busTypeController.dispose();
    _inoutServiceController.dispose();
    _busSwitchingSchemeController.dispose();
    super.dispose();
  }
}