import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/marker_data.dart';
import '../services/database_service.dart';
import '../services/picklist_service.dart';

/// ✅ GOS (Grounding Switch) Attributes Dialog with offline DB dropdowns and photo capture
class GOSAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const GOSAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<GOSAttributesDialog> createState() => _GOSAttributesDialogState();
}

class _GOSAttributesDialogState extends State<GOSAttributesDialog> {
  // Controllers for all fields
  late TextEditingController _stationCodeController;
  late TextEditingController _bayIdController;
  late TextEditingController _bayNameController;
  late TextEditingController _gosIdController;
  late TextEditingController _gosNameController;
  late TextEditingController _assetCodeController;
  late TextEditingController _isEarthSwitchProvidedController;
  late TextEditingController _serialNumberController;
  late TextEditingController _yomController;
  late TextEditingController _docController;
  late TextEditingController _highestSystemVoltageController;
  late TextEditingController _ratedVoltageController;
  late TextEditingController _ratedStimeWstCurrentController;
  late TextEditingController _ratedStimeWstCurrentDurController;
  late TextEditingController _ratedImpulseWithstandVoltageController;
  late TextEditingController _equipmentController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _sourceIdController;

  // Dropdown VID values
  late String? _make;
  late String? _gosStatus;
  late String? _typeOfIsolator;
  late String? _inOutService;
  late String? _operatingMechanism;
  late String? _isEarthSwitchProvided;
  late String? _voltageClass;

  // ✅ Store display values immediately when dropdown is selected
  late final Map<String, String> _dropdownDisplayValues = {
    'MAKE': '',
    'GOS_STATUS': '',
    'TYPE_OF_ISOLATOR': '',
    'INOUTSERVICE': '',
    'OPERATING_MECHANISM': '',
    'IS_EARTH_SWITCH_PROVIDED': '',
    'VOLTAGE_CLASS': '',
  };

  // ✅ Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _gosPhotos = [];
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
    _stationCodeController = TextEditingController(
      text: widget.markerData.attributes?['STATION_CODE'] ?? '',
    );
    _bayIdController = TextEditingController(
      text: widget.markerData.attributes?['BAY_ID'] ?? '',
    );
    _bayNameController = TextEditingController(
      text: widget.markerData.attributes?['BAY_NAME'] ?? '',
    );
    _gosIdController = TextEditingController(
      text: widget.markerData.attributes?['GOS_ID'] ?? '',
    );
    _gosNameController = TextEditingController(
      text: widget.markerData.attributes?['GOS_NAME'] ?? '',
    );
    _assetCodeController = TextEditingController(
      text: widget.markerData.attributes?['ASSETCODE'] ?? '',
    );
    _isEarthSwitchProvidedController = TextEditingController(
      text: widget.markerData.attributes?['IS_EARTH_SWITCH_PROVIDED'] ?? '',
    );
    _serialNumberController = TextEditingController(
      text: widget.markerData.attributes?['SERIAL_NUMBER'] ?? '',
    );
    _yomController = TextEditingController(
      text: widget.markerData.attributes?['YOM'] ?? '',
    );
    _docController = TextEditingController(
      text: widget.markerData.attributes?['DOC'] ?? '',
    );
    _highestSystemVoltageController = TextEditingController(
      text: widget.markerData.attributes?['HIGHEST_SYSTEM_VOLTAGE'] ?? '',
    );
    _ratedVoltageController = TextEditingController(
      text: widget.markerData.attributes?['RATED_VOLTAGE'] ?? '',
    );
    _ratedStimeWstCurrentController = TextEditingController(
      text: widget.markerData.attributes?['RATED_STIME_WST_CURRENT'] ?? '',
    );
    _ratedStimeWstCurrentDurController = TextEditingController(
      text: widget.markerData.attributes?['RATED_STIME_WST_CURRENT_DUR'] ?? '',
    );
    _ratedImpulseWithstandVoltageController = TextEditingController(
      text: widget.markerData.attributes?['RATED_IMPULSE_WITHSTAND_VOLTAGE'] ?? '',
    );
    _equipmentController = TextEditingController(
      text: widget.markerData.attributes?['EQUIPMENT'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DIVISION_CODE'] ?? '',
    );
    _sourceIdController = TextEditingController(
      text: widget.markerData.attributes?['SOURCE_ID'] ?? '',
    );
  }

  void _initializeDropdowns() {
    _make = null;
    _gosStatus = null;
    _typeOfIsolator = null;
    _inOutService = null;
    _operatingMechanism = null;
    _isEarthSwitchProvided = null;
    _voltageClass = null;
  }

  /// ✅ Load existing photos from marker data
  void _loadExistingPhotos() {
    if (widget.markerData.photos.isNotEmpty) {
      try {
        final base64Photos = widget.markerData.photos;
        if (kDebugMode) {
          print('📸 Loading ${base64Photos.length} photos from DB...');
        }

        setState(() {
          _gosPhotos = base64Photos.map((photoMap) {
            final base64Data = photoMap['base64Data'] as String?;
            final fileType = photoMap['fileType'] as String? ?? 'jpg';

            if (base64Data == null || base64Data.isEmpty) return null;

            try {
              final bytes = base64Decode(base64Data);
              final tempFile = File(
                  '${Directory.systemTemp.path}/temp_gos_${DateTime.now().millisecondsSinceEpoch}.$fileType');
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
          print('✅ Loaded ${_gosPhotos.length} photos from Base64');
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

    for (int i = 0; i < _gosPhotos.length; i++) {
      final file = _gosPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_gosPhotos.length}...');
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
        print('📦 Loading picklist options from OFFLINE DB for GOS...');
      }

      final fields = {
        'MAKE': 'MAKE',
        'GOS_STATUS': 'GOS_STATUS',
        'TYPE_OF_ISOLATOR': 'TYPE_OF_ISOLATOR',
        'INOUTSERVICE': 'INOUTSERVICE',
        'OPERATING_MECHANISM': 'OPERATING_MECHANISM',
        'IS_EARTH_SWITCH_PROVIDED': 'IS_EARTH_SWITCH_PROVIDED',
        'VOLTAGE_CLASS': 'VOLTAGE_CLASS',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems =
          await _picklistService.getDropdownMenuItems('GOS', field);
          items[field] = fieldItems;

          final vidMap =
          await _picklistService.getVidToValueMap('GOS', field);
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
        print('✅ All picklist options loaded from offline DB for GOS');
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

    final savedMake = widget.markerData.attributes?['MAKE'];
    final savedGosStatus = widget.markerData.attributes?['GOS_STATUS'];
    final savedTypeOfIsolator =
    widget.markerData.attributes?['TYPE_OF_ISOLATOR'];
    final savedInOutService = widget.markerData.attributes?['INOUTSERVICE'];
    final savedOperatingMechanism =
    widget.markerData.attributes?['OPERATING_MECHANISM'];
    final savedIsEarthSwitchProvided =
    widget.markerData.attributes?['IS_EARTH_SWITCH_PROVIDED'];
    final savedVoltageClass = widget.markerData.attributes?['VOLTAGE_CLASS'];

    if (kDebugMode) {
      print('📥 Saved display values:');
    }
    if (kDebugMode) {
      print('   VOLTAGE_CLASS: "$savedVoltageClass"');
    }
    if (kDebugMode) {
      print('   MAKE: "$savedMake"');
    }
    if (kDebugMode) {
      print('   GOS_STATUS: "$savedGosStatus"');
    }
    if (kDebugMode) {
      print('   TYPE_OF_ISOLATOR: "$savedTypeOfIsolator"');
    }
    if (kDebugMode) {
      print('   INOUTSERVICE: "$savedInOutService"');
    }
    if (kDebugMode) {
      print('   OPERATING_MECHANISM: "$savedOperatingMechanism"');
    }
    if (kDebugMode) {
      print('   IS_EARTH_SWITCH_PROVIDED: "$savedIsEarthSwitchProvided"');
    }

    // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching (same as Tower)
    _voltageClass = _getVidFromDisplayValue('VOLTAGE_CLASS', savedVoltageClass);
    _make = _getVidFromDisplayValue('MAKE', savedMake);
    _gosStatus = _getVidFromDisplayValue('GOS_STATUS', savedGosStatus);
    _typeOfIsolator =
        _getVidFromDisplayValue('TYPE_OF_ISOLATOR', savedTypeOfIsolator);
    _inOutService =
        _getVidFromDisplayValue('INOUTSERVICE', savedInOutService);
    _operatingMechanism = _getVidFromDisplayValue(
        'OPERATING_MECHANISM', savedOperatingMechanism);
    _isEarthSwitchProvided = _getVidFromDisplayValue(
        'IS_EARTH_SWITCH_PROVIDED', savedIsEarthSwitchProvided);

    if (kDebugMode) {
      print('✅ Restored VIDs:');
    }
    if (kDebugMode) {
      print('   _voltageClass = $_voltageClass');
    }
    if (kDebugMode) {
      print('   _make = $_make');
    }
    if (kDebugMode) {
      print('   _gosStatus = $_gosStatus');
    }
    if (kDebugMode) {
      print('   _typeOfIsolator = $_typeOfIsolator');
    }
    if (kDebugMode) {
      print('   _inOutService = $_inOutService');
    }
    if (kDebugMode) {
      print('   _operatingMechanism = $_operatingMechanism');
    }
    if (kDebugMode) {
      print('   _isEarthSwitchProvided = $_isEarthSwitchProvided');
    }

    // ✅ Restore display values for reference (used when saving)
    _dropdownDisplayValues['VOLTAGE_CLASS'] = savedVoltageClass ?? '';
    _dropdownDisplayValues['MAKE'] = savedMake ?? '';
    _dropdownDisplayValues['GOS_STATUS'] = savedGosStatus ?? '';
    _dropdownDisplayValues['TYPE_OF_ISOLATOR'] = savedTypeOfIsolator ?? '';
    _dropdownDisplayValues['INOUTSERVICE'] = savedInOutService ?? '';
    _dropdownDisplayValues['OPERATING_MECHANISM'] =
        savedOperatingMechanism ?? '';
    _dropdownDisplayValues['IS_EARTH_SWITCH_PROVIDED'] =
        savedIsEarthSwitchProvided ?? '';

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
          _gosPhotos.add(File(persistentPath));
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
          _gosPhotos.addAll(persistentPhotos);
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
      _gosPhotos.removeAt(index);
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
          'gos_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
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
    return null;
  }

  /// ✅ Save GOS attributes to LOCAL DB ONLY
  Future<void> _saveAttributes() async {
    final errors = <String>[];

    if (_validateRequired(_stationCodeController.text, 'Station Code') !=
        null) {
      errors.add('Station Code is required');
    }
    if (_validateRequired(_bayNameController.text, 'Bay Name') != null) {
      errors.add('Bay Name is required');
    }
    if (_validateRequired(_gosIdController.text, 'GOS ID') != null) {
      errors.add('GOS ID is required');
    }
    if (_validateRequired(_gosNameController.text, 'GOS Name') != null) {
      errors.add('GOS Name is required');
    }
    if (_voltageClass == null || _voltageClass!.isEmpty) {
      errors.add('Voltage Class is required');
    }
    if (_make == null || _make!.isEmpty) {
      errors.add('Make is required');
    }
    if (_validateRequired(_assetCodeController.text, 'Asset Code') != null) {
      errors.add('Asset Code is required');
    }
    if (_validateNumber(_yomController.text, 'YOM') != null) {
      errors.add('YOM is required and must be a number');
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
        print('💾 SAVING GOS ATTRIBUTES');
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
        print('🔄 Converting ${_gosPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      final attributes = {
        'STATION_CODE': _stationCodeController.text,
        'BAY_ID': _bayIdController.text,
        'BAY_NAME': _bayNameController.text,
        'GOS_ID': _gosIdController.text,
        'GOS_NAME': _gosNameController.text,
        'ASSETCODE': _assetCodeController.text,

        // ✅ Use DISPLAY VALUES (not VID)
        'VOLTAGE_CLASS': _dropdownDisplayValues['VOLTAGE_CLASS'] ?? '',
        'MAKE': _dropdownDisplayValues['MAKE'] ?? '',
        'GOS_STATUS': _dropdownDisplayValues['GOS_STATUS'] ?? '',
        'TYPE_OF_ISOLATOR': _dropdownDisplayValues['TYPE_OF_ISOLATOR'] ?? '',
        'INOUTSERVICE': _dropdownDisplayValues['INOUTSERVICE'] ?? '',
        'OPERATING_MECHANISM':
        _dropdownDisplayValues['OPERATING_MECHANISM'] ?? '',
        'IS_EARTH_SWITCH_PROVIDED':
        _dropdownDisplayValues['IS_EARTH_SWITCH_PROVIDED'] ?? '',

        'SERIAL_NUMBER': _serialNumberController.text,
        'DOC': _docController.text,
        'YOM': _yomController.text,
        'HIGHEST_SYSTEM_VOLTAGE': _highestSystemVoltageController.text,
        'RATED_VOLTAGE': _ratedVoltageController.text,
        'RATED_STIME_WST_CURRENT': _ratedStimeWstCurrentController.text,
        'RATED_STIME_WST_CURRENT_DUR':
        _ratedStimeWstCurrentDurController.text,
        'RATED_IMPULSE_WITHSTAND_VOLTAGE':
        _ratedImpulseWithstandVoltageController.text,
        'EQUIPMENT': _equipmentController.text,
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
            key.contains('MAKE') ||
            key.contains('STATUS') ||
            key.contains('ISOLATOR') ||
            key.contains('SERVICE') ||
            key.contains('MECHANISM') ||
            key.contains('EARTH')) {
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
                '✅ GOS attributes saved locally\n⏳ Click sync to upload'),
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

  /// ✅ Delete GOS
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ GOS removed from offline data'),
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
                  const Icon(Icons.cloud_download,
                      color: Colors.teal, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'GOS (Grounding Switch) Details',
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
                controller: _gosIdController,
                decoration: InputDecoration(
                  labelText: 'GOS ID *',
                  hintText: 'e.g., GOS-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _gosNameController,
                decoration: InputDecoration(
                  labelText: 'GOS Name *',
                  hintText: 'e.g., Main Grounding Switch',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bayNameController,
                decoration: InputDecoration(
                  labelText: 'Bay Name *',
                  hintText: 'e.g., GOS Bay-A',
                  prefixIcon: const Icon(Icons.room),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bayIdController,
                decoration: InputDecoration(
                  labelText: 'Bay ID',
                  hintText: 'e.g., BAY-01',
                  prefixIcon: const Icon(Icons.numbers),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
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

              // Voltage & Type Section
              Text(
                'Voltage & Type Information',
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
                        borderRadius: BorderRadius.circular(8)),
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

              // ✅ TYPE_OF_ISOLATOR Dropdown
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
                  value: _typeOfIsolator,
                  decoration: InputDecoration(
                    labelText: 'Type of Isolator',
                    hintText: 'Select isolator type',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['TYPE_OF_ISOLATOR'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('TYPE_OF_ISOLATOR', value);
                      setState(() {
                        _typeOfIsolator = value;
                        _dropdownDisplayValues['TYPE_OF_ISOLATOR'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ TYPE_OF_ISOLATOR: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ IS_EARTH_SWITCH_PROVIDED Dropdown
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
                  value: _isEarthSwitchProvided,
                  decoration: InputDecoration(
                    labelText: 'Is Earth Switch Provided',
                    hintText: 'Select yes or no',
                    prefixIcon: const Icon(Icons.check_circle),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['IS_EARTH_SWITCH_PROVIDED'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue(
                          'IS_EARTH_SWITCH_PROVIDED', value);
                      setState(() {
                        _isEarthSwitchProvided = value;
                        _dropdownDisplayValues['IS_EARTH_SWITCH_PROVIDED'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ IS_EARTH_SWITCH_PROVIDED: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 20),

              // Technical Details Section
              Text(
                'Technical Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // ✅ MAKE Dropdown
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
                  value: _make,
                  decoration: InputDecoration(
                    labelText: 'Make *',
                    hintText: 'Select make',
                    prefixIcon: const Icon(Icons.build),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['MAKE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue('MAKE', value);
                      setState(() {
                        _make = value;
                        _dropdownDisplayValues['MAKE'] = displayValue;
                      });
                      if (kDebugMode) {
                        print('✅ MAKE: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 12),

              TextField(
                controller: _serialNumberController,
                decoration: InputDecoration(
                  labelText: 'Serial Number',
                  hintText: 'e.g., SN-12345678',
                  prefixIcon: const Icon(Icons.numbers),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _yomController,
                decoration: InputDecoration(
                  labelText: 'Year of Manufacturing',
                  hintText: 'YYYY',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _docController,
                decoration: InputDecoration(
                  labelText: 'Date of Commission (DOC)',
                  hintText: 'YYYY-MM-DD',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Ratings Section
              Text(
                'Ratings & Specifications',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _highestSystemVoltageController,
                decoration: InputDecoration(
                  labelText: 'Highest System Voltage (kV)',
                  hintText: 'e.g., 36',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedVoltageController,
                decoration: InputDecoration(
                  labelText: 'Rated Voltage (kV)',
                  hintText: 'e.g., 33, 132',
                  prefixIcon: const Icon(Icons.electrical_services),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedStimeWstCurrentController,
                decoration: InputDecoration(
                  labelText: 'Rated Short Time Withstand Current (A)',
                  hintText: 'e.g., 3150',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedStimeWstCurrentDurController,
                decoration: InputDecoration(
                  labelText: 'Rated Short Time Withstand Current Duration',
                  hintText: 'e.g., 30s',
                  prefixIcon: const Icon(Icons.timer),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedImpulseWithstandVoltageController,
                decoration: InputDecoration(
                  labelText: 'Rated Impulse Withstand Voltage (kV)',
                  hintText: 'e.g., 170',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ OPERATING_MECHANISM Dropdown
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
                  value: _operatingMechanism,
                  decoration: InputDecoration(
                    labelText: 'Operating Mechanism',
                    hintText: 'Select operating mechanism',
                    prefixIcon: const Icon(Icons.settings),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['OPERATING_MECHANISM'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('OPERATING_MECHANISM', value);
                      setState(() {
                        _operatingMechanism = value;
                        _dropdownDisplayValues['OPERATING_MECHANISM'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ OPERATING_MECHANISM: VID=$value → Display=$displayValue');
                      }
                    }
                  },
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

              // ✅ GOS_STATUS Dropdown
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
                  value: _gosStatus,
                  decoration: InputDecoration(
                    labelText: 'GOS Status',
                    hintText: 'Select status',
                    prefixIcon: const Icon(Icons.power_settings_new),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['GOS_STATUS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('GOS_STATUS', value);
                      setState(() {
                        _gosStatus = value;
                        _dropdownDisplayValues['GOS_STATUS'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ GOS_STATUS: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ INOUTSERVICE Dropdown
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
                  value: _inOutService,
                  decoration: InputDecoration(
                    labelText: 'In/Out of Service',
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
                        _inOutService = value;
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

              TextField(
                controller: _equipmentController,
                decoration: InputDecoration(
                  labelText: 'Equipment',
                  hintText: 'e.g., Equipment Type',
                  prefixIcon: const Icon(Icons.devices),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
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
              const SizedBox(height: 20),

              // ✅ Photo Section
              Text(
                'GOS Photos',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed:
                    _isLoadingPhotos ? null : _capturePhotoFromCamera,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Capture'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue),
                  ),
                  ElevatedButton.icon(
                    onPressed:
                    _isLoadingPhotos ? null : _pickPhotosFromGallery,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue),
                  ),
                ],
              ),
              const SizedBox(height: 12),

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
                      '📸 ${_gosPhotos.length} photo(s) attached',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (_gosPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _gosPhotos.length,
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
                              _gosPhotos[index],
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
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
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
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
    _bayIdController.dispose();
    _bayNameController.dispose();
    _gosIdController.dispose();
    _gosNameController.dispose();
    _assetCodeController.dispose();
    _isEarthSwitchProvidedController.dispose();
    _serialNumberController.dispose();
    _yomController.dispose();
    _docController.dispose();
    _highestSystemVoltageController.dispose();
    _ratedVoltageController.dispose();
    _ratedStimeWstCurrentController.dispose();
    _ratedStimeWstCurrentDurController.dispose();
    _ratedImpulseWithstandVoltageController.dispose();
    _equipmentController.dispose();
    _divisionCodeController.dispose();
    _sourceIdController.dispose();
    super.dispose();
  }
}