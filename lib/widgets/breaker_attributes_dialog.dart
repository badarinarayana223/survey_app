import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/marker_data.dart';
import '../services/database_service.dart';
import '../services/picklist_service.dart';
import 'dart:convert';

/// ✅ Breaker Attributes Dialog with offline DB dropdowns and photo capture
class BreakerAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const BreakerAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<BreakerAttributesDialog> createState() =>
      _BreakerAttributesDialogState();
}

class _BreakerAttributesDialogState extends State<BreakerAttributesDialog> {
  // Controllers for all fields
  late TextEditingController _stationCodeController;
  late TextEditingController _breakerIdController;
  late TextEditingController _breakerNameController;
  late TextEditingController _breakingCapacityController;
  late TextEditingController _makingCapacityController;
  late TextEditingController _assetCodeController;
  late TextEditingController _bayIdController;
  late TextEditingController _bayNameController;
  late TextEditingController _serialNumberController;
  late TextEditingController _yomController;
  late TextEditingController _docController;
  late TextEditingController _highestSystemVoltageController;
  late TextEditingController _operatingDcVoltageController;
  late TextEditingController _ratedStimeWstCurrentController;
  late TextEditingController _ratedStimeWstDurTimeController;
  late TextEditingController _normalCurrentController;
  late TextEditingController _ratedFillingGasPressureController;
  late TextEditingController _ratedMaxGasPressureController;
  late TextEditingController _ratedLockoutGasPressureController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _sourceIdController;
  late TextEditingController _geomController;

  // ✅ Dropdown VID values - FROM OFFLINE DB
  late String? _breakerMake;
  late String? _insulatingMedium;
  late String? _operatingMechanism;
  late String? _remoteOperationStatus;
  late String? _eieOperationStatus;
  late String? _statusOpenClose;
  late String? _inOutService;
  late String? _voltageClass;

  // ✅ Store display values immediately when dropdown is selected
  late final Map<String, String> _dropdownDisplayValues = {
    'BREAKER_MAKE': '',
    'VOLTAGE_CLASS': '',
    'INSULATING_MEDIUM': '',
    'OPERATING_MECHANISM': '',
    'STATUS_OPEN_CLOSE': '',
    'INOUTSERVICE': '',
    'REMOTE_OPERATION_S_STATUS': '',
    'EIE_OPERATION_S_STATUS': '',
  };

  // ✅ Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _breakerPhotos = [];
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
    _breakerIdController = TextEditingController(
      text: widget.markerData.attributes?['BREAKER_ID'] ?? '',
    );
    _breakerNameController = TextEditingController(
      text: widget.markerData.attributes?['BREAKER_NAME'] ?? '',
    );
    _breakingCapacityController = TextEditingController(
      text: widget.markerData.attributes?['BREAKING_CAPACITY'] ?? '',
    );
    _makingCapacityController = TextEditingController(
      text: widget.markerData.attributes?['MAKING_CAPACITY'] ?? '',
    );
    _assetCodeController = TextEditingController(
      text: widget.markerData.attributes?['ASSETCODE'] ?? '',
    );
    _bayIdController = TextEditingController(
      text: widget.markerData.attributes?['BAY_ID'] ?? '',
    );
    _bayNameController = TextEditingController(
      text: widget.markerData.attributes?['BAY_NAME'] ?? '',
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
    _operatingDcVoltageController = TextEditingController(
      text: widget.markerData.attributes?['OPERATING_DC_VOLTAGE'] ?? '',
    );
    _ratedStimeWstCurrentController = TextEditingController(
      text: widget.markerData.attributes?['RATED_STIME_WST_CURRENT'] ?? '',
    );
    _ratedStimeWstDurTimeController = TextEditingController(
      text: widget.markerData.attributes?['RATED_STIME_WST_DUR_TIME'] ?? '',
    );
    _normalCurrentController = TextEditingController(
      text: widget.markerData.attributes?['NORMAL_CURRENT'] ?? '',
    );
    _ratedFillingGasPressureController = TextEditingController(
      text: widget.markerData.attributes?['RATED_FILLING_GAS_PRESSURE'] ?? '',
    );
    _ratedMaxGasPressureController = TextEditingController(
      text: widget.markerData.attributes?['RATED_MAX_GAS_PRESSURE'] ?? '',
    );
    _ratedLockoutGasPressureController = TextEditingController(
      text: widget.markerData.attributes?['RATED_LOCKOUT_GAS_PRESSURE'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DIVISION_CODE'] ?? '',
    );
    _sourceIdController = TextEditingController(
      text: widget.markerData.attributes?['SOURCE_ID'] ?? '',
    );
    _geomController = TextEditingController(
      text: widget.markerData.attributes?['GEOM'] ?? '',
    );
  }

  void _initializeDropdowns() {
    _breakerMake = null;
    _insulatingMedium = null;
    _operatingMechanism = null;
    _remoteOperationStatus = null;
    _eieOperationStatus = null;
    _statusOpenClose = null;
    _inOutService = null;
    _voltageClass = null;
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
          _breakerPhotos = base64Photos.map((photoMap) {
            final base64Data = photoMap['base64Data'] as String?;
            final fileType = photoMap['fileType'] as String? ?? 'jpg';

            if (base64Data == null || base64Data.isEmpty) return null;

            try {
              final bytes = base64Decode(base64Data);
              final tempFile = File(
                  '${Directory.systemTemp.path}/temp_breaker_${DateTime.now().millisecondsSinceEpoch}.$fileType');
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
          print('✅ Loaded ${_breakerPhotos.length} photos from Base64');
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

    for (int i = 0; i < _breakerPhotos.length; i++) {
      final file = _breakerPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_breakerPhotos.length}...');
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
        print('📦 Loading picklist options from OFFLINE DB...');
      }

      final fields = {
        'BREAKER_MAKE': 'BREAKER_MAKE',
        'INSULATING_MEDIUM': 'INSULATING_MEDIUM',
        'OPERATING_MECHANISM': 'OPERATING_MECHANISM',
        'REMOTE_OPERATION_S_STATUS': 'REMOTE_OPERATION_S_STATUS',
        'ELE_OPERATION_S_STATUS': 'ELE_OPERATION_S_STATUS',
        'STATUS__OPEN_CLOSE': 'STATUS__OPEN_CLOSE',
        'INOUTSERVICE': 'INOUTSERVICE',
        'VOLTAGE_CLASS': 'VOLTAGE_CLASS',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems =
          await _picklistService.getDropdownMenuItems('BREAKER', field);
          items[field] = fieldItems;

          final vidMap =
          await _picklistService.getVidToValueMap('BREAKER', field);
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

    final savedBreakerMake = widget.markerData.attributes?['BREAKER_MAKE'];
    final savedInsulatingMedium =
    widget.markerData.attributes?['INSULATING_MEDIUM'];
    final savedOperatingMechanism =
    widget.markerData.attributes?['OPERATING_MECHANISM'];
    final savedRemoteOperationStatus =
    widget.markerData.attributes?['REMOTE_OPERATION_S_STATUS'];
    final savedEieOperationStatus =
    widget.markerData.attributes?['EIE_OPERATION_S_STATUS'];
    final savedStatusOpenClose =
    widget.markerData.attributes?['STATUS_OPEN_CLOSE'];
    final savedInOutService = widget.markerData.attributes?['INOUTSERVICE'];
    final savedVoltageClass = widget.markerData.attributes?['VOLTAGE_CLASS'];

    if (kDebugMode) {
      print('📥 Saved display values:');
    }
    if (kDebugMode) {
      print('   BREAKER_MAKE: "$savedBreakerMake"');
    }
    if (kDebugMode) {
      print('   VOLTAGE_CLASS: "$savedVoltageClass"');
    }
    if (kDebugMode) {
      print('   INSULATING_MEDIUM: "$savedInsulatingMedium"');
    }
    if (kDebugMode) {
      print('   OPERATING_MECHANISM: "$savedOperatingMechanism"');
    }
    if (kDebugMode) {
      print('   STATUS_OPEN_CLOSE: "$savedStatusOpenClose"');
    }
    if (kDebugMode) {
      print('   INOUTSERVICE: "$savedInOutService"');
    }
    if (kDebugMode) {
      print('   REMOTE_OPERATION_S_STATUS: "$savedRemoteOperationStatus"');
    }
    if (kDebugMode) {
      print('   EIE_OPERATION_S_STATUS: "$savedEieOperationStatus"');
    }

    // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching (same as Tower)
    // Note: ELE_OPERATION_S_STATUS is the picklist key, EIE_OPERATION_S_STATUS is the saved attribute key
    _breakerMake =
        _getVidFromDisplayValue('BREAKER_MAKE', savedBreakerMake);
    _insulatingMedium =
        _getVidFromDisplayValue('INSULATING_MEDIUM', savedInsulatingMedium);
    _operatingMechanism =
        _getVidFromDisplayValue('OPERATING_MECHANISM', savedOperatingMechanism);
    _remoteOperationStatus = _getVidFromDisplayValue(
        'REMOTE_OPERATION_S_STATUS', savedRemoteOperationStatus);
    _eieOperationStatus = _getVidFromDisplayValue(
        'ELE_OPERATION_S_STATUS', savedEieOperationStatus);
    _statusOpenClose =
        _getVidFromDisplayValue('STATUS__OPEN_CLOSE', savedStatusOpenClose);
    _inOutService =
        _getVidFromDisplayValue('INOUTSERVICE', savedInOutService);
    _voltageClass =
        _getVidFromDisplayValue('VOLTAGE_CLASS', savedVoltageClass);

    if (kDebugMode) {
      print('✅ Restored VIDs:');
    }
    if (kDebugMode) {
      print('   _breakerMake = $_breakerMake');
    }
    if (kDebugMode) {
      print('   _voltageClass = $_voltageClass');
    }
    if (kDebugMode) {
      print('   _insulatingMedium = $_insulatingMedium');
    }
    if (kDebugMode) {
      print('   _operatingMechanism = $_operatingMechanism');
    }
    if (kDebugMode) {
      print('   _statusOpenClose = $_statusOpenClose');
    }
    if (kDebugMode) {
      print('   _inOutService = $_inOutService');
    }
    if (kDebugMode) {
      print('   _remoteOperationStatus = $_remoteOperationStatus');
    }
    if (kDebugMode) {
      print('   _eieOperationStatus = $_eieOperationStatus');
    }

    // ✅ Restore display values for reference (used when saving)
    _dropdownDisplayValues['BREAKER_MAKE'] = savedBreakerMake ?? '';
    _dropdownDisplayValues['VOLTAGE_CLASS'] = savedVoltageClass ?? '';
    _dropdownDisplayValues['INSULATING_MEDIUM'] = savedInsulatingMedium ?? '';
    _dropdownDisplayValues['OPERATING_MECHANISM'] =
        savedOperatingMechanism ?? '';
    _dropdownDisplayValues['STATUS_OPEN_CLOSE'] = savedStatusOpenClose ?? '';
    _dropdownDisplayValues['INOUTSERVICE'] = savedInOutService ?? '';
    _dropdownDisplayValues['REMOTE_OPERATION_S_STATUS'] =
        savedRemoteOperationStatus ?? '';
    _dropdownDisplayValues['EIE_OPERATION_S_STATUS'] =
        savedEieOperationStatus ?? '';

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
          _breakerPhotos.add(File(persistentPath));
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
          _breakerPhotos.addAll(persistentPhotos);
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
      _breakerPhotos.removeAt(index);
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
          'breaker_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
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

  /// ✅ Save breaker attributes to LOCAL DB ONLY
  Future<void> _saveAttributes() async {
    final errors = <String>[];

    if (_validateRequired(_stationCodeController.text, 'Station Code') !=
        null) {
      errors.add('Station Code is required');
    }
    if (_validateRequired(_bayNameController.text, 'Bay Name') != null) {
      errors.add('Bay Name is required');
    }
    if (_breakerMake == null || _breakerMake!.isEmpty) {
      errors.add('Breaker Make is required');
    }
    if (_validateRequired(_breakerIdController.text, 'Breaker ID') != null) {
      errors.add('Breaker ID is required');
    }
    if (_validateRequired(_breakerNameController.text, 'Breaker Name') !=
        null) {
      errors.add('Breaker Name is required');
    }
    if (_validateNumber(
        _breakingCapacityController.text, 'Breaking Capacity') !=
        null) {
      errors.add('Breaking Capacity is required and must be a number');
    }
    if (_validateNumber(_makingCapacityController.text, 'Making Capacity') !=
        null) {
      errors.add('Making Capacity is required and must be a number');
    }
    if (_validateRequired(_assetCodeController.text, 'Asset Code') != null) {
      errors.add('Asset Code is required');
    }
    if (_voltageClass == null || _voltageClass!.isEmpty) {
      errors.add('Voltage Class is required');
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
        print('💾 SAVING BREAKER ATTRIBUTES');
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
        print('🔄 Converting ${_breakerPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      final attributes = {
        'STATION_CODE': _stationCodeController.text,

        // ✅ Use DISPLAY VALUES (not VID)
        'BREAKER_MAKE': _dropdownDisplayValues['BREAKER_MAKE'] ?? '',
        'VOLTAGE_CLASS': _dropdownDisplayValues['VOLTAGE_CLASS'] ?? '',
        'INSULATING_MEDIUM': _dropdownDisplayValues['INSULATING_MEDIUM'] ?? '',
        'OPERATING_MECHANISM':
        _dropdownDisplayValues['OPERATING_MECHANISM'] ?? '',
        'STATUS_OPEN_CLOSE': _dropdownDisplayValues['STATUS_OPEN_CLOSE'] ?? '',
        'INOUTSERVICE': _dropdownDisplayValues['INOUTSERVICE'] ?? '',
        'REMOTE_OPERATION_S_STATUS':
        _dropdownDisplayValues['REMOTE_OPERATION_S_STATUS'] ?? '',
        'EIE_OPERATION_S_STATUS':
        _dropdownDisplayValues['EIE_OPERATION_S_STATUS'] ?? '',

        // Text fields
        'BREAKER_ID': _breakerIdController.text,
        'BREAKER_NAME': _breakerNameController.text,
        'BREAKING_CAPACITY': _breakingCapacityController.text,
        'MAKING_CAPACITY': _makingCapacityController.text,
        'ASSETCODE': _assetCodeController.text,
        'BAY_ID': _bayIdController.text,
        'BAY_NAME': _bayNameController.text,
        'SERIAL_NUMBER': _serialNumberController.text,
        'DOC': _docController.text,
        'YOM': _yomController.text,
        'HIGHEST_SYSTEM_VOLTAGE': _highestSystemVoltageController.text,
        'OPERATING_DC_VOLTAGE': _operatingDcVoltageController.text,
        'RATED_STIME_WST_CURRENT': _ratedStimeWstCurrentController.text,
        'RATED_STIME_WST_DUR_TIME': _ratedStimeWstDurTimeController.text,
        'NORMAL_CURRENT': _normalCurrentController.text,
        'RATED_FILLING_GAS_PRESSURE': _ratedFillingGasPressureController.text,
        'RATED_MAX_GAS_PRESSURE': _ratedMaxGasPressureController.text,
        'RATED_LOCKOUT_GAS_PRESSURE': _ratedLockoutGasPressureController.text,
        'DIVISION_CODE': _divisionCodeController.text,
        'SOURCE_ID': _sourceIdController.text,
        'GEOM': _geomController.text,
      };

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('✅ Final attributes to be saved:');
      }
      attributes.forEach((key, value) {
        if (key.contains('BREAKER') ||
            key.contains('VOLTAGE') ||
            key.contains('INSULATING') ||
            key.contains('OPERATING') ||
            key.contains('STATUS') ||
            key.contains('INOUT') ||
            key.contains('REMOTE') ||
            key.contains('EIE')) {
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
                '✅ Breaker attributes saved locally\n⏳ Click sync to upload'),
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

  /// ✅ Delete breaker
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Breaker removed from offline data'),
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
                  const Icon(Icons.power_settings_new,
                      color: Colors.orange, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Breaker Details',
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

              // ✅ BREAKER_MAKE Dropdown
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
                  value: _breakerMake,
                  decoration: InputDecoration(
                    labelText: 'Breaker Make *',
                    hintText: 'Select breaker make',
                    prefixIcon: const Icon(Icons.build),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['BREAKER_MAKE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('BREAKER_MAKE', value);
                      setState(() {
                        _breakerMake = value;
                        _dropdownDisplayValues['BREAKER_MAKE'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ BREAKER_MAKE: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 12),

              TextField(
                controller: _breakerIdController,
                decoration: InputDecoration(
                  labelText: 'Breaker ID *',
                  hintText: 'e.g., BRK-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _breakerNameController,
                decoration: InputDecoration(
                  labelText: 'Breaker Name *',
                  hintText: 'e.g., Main CB',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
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

              // Capacity & Ratings Section
              Text(
                'Capacity & Ratings',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _breakingCapacityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Breaking Capacity (MVA) *',
                  hintText: 'e.g., 2500',
                  prefixIcon: const Icon(Icons.trending_down),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _makingCapacityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Making Capacity (MVA) *',
                  hintText: 'e.g., 5000',
                  prefixIcon: const Icon(Icons.trending_up),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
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
                controller: _normalCurrentController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Normal Current (A)',
                  hintText: 'e.g., 1000',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _operatingDcVoltageController,
                decoration: InputDecoration(
                  labelText: 'Operating DC Voltage (V)',
                  hintText: 'e.g., 220, 110',
                  prefixIcon: const Icon(Icons.electrical_services),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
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
                controller: _bayIdController,
                decoration: InputDecoration(
                  labelText: 'Bay ID',
                  hintText: 'e.g., BAY-01',
                  prefixIcon: const Icon(Icons.room),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bayNameController,
                decoration: InputDecoration(
                  labelText: 'Bay Name *',
                  prefixIcon: const Icon(Icons.business),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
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
                  labelText: 'Year of Manufacturing *',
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
                  labelText: 'Date of Commission',
                  hintText: 'YYYY-MM-DD',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ INSULATING_MEDIUM Dropdown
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
                  value: _insulatingMedium,
                  decoration: InputDecoration(
                    labelText: 'Insulating Medium',
                    hintText: 'Select insulating medium',
                    prefixIcon: const Icon(Icons.water_drop),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['INSULATING_MEDIUM'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('INSULATING_MEDIUM', value);
                      setState(() {
                        _insulatingMedium = value;
                        _dropdownDisplayValues['INSULATING_MEDIUM'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ INSULATING_MEDIUM: VID=$value → Display=$displayValue');
                      }
                    }
                  },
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
              const SizedBox(height: 12),

              // ✅ STATUS__OPEN_CLOSE Dropdown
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
                  value: _statusOpenClose,
                  decoration: InputDecoration(
                    labelText: 'Status (Open/Close)',
                    hintText: 'Select status',
                    prefixIcon: const Icon(Icons.power_settings_new),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['STATUS__OPEN_CLOSE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('STATUS__OPEN_CLOSE', value);
                      setState(() {
                        _statusOpenClose = value;
                        _dropdownDisplayValues['STATUS_OPEN_CLOSE'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ STATUS_OPEN_CLOSE: VID=$value → Display=$displayValue');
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
                    prefixIcon: const Icon(Icons.info),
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

              // ✅ REMOTE_OPERATION_S_STATUS Dropdown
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
                  value: _remoteOperationStatus,
                  decoration: InputDecoration(
                    labelText: 'Remote Operation Status',
                    hintText: 'Select remote operation status',
                    prefixIcon: const Icon(Icons.cloud),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['REMOTE_OPERATION_S_STATUS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue(
                          'REMOTE_OPERATION_S_STATUS', value);
                      setState(() {
                        _remoteOperationStatus = value;
                        _dropdownDisplayValues['REMOTE_OPERATION_S_STATUS'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ REMOTE_OPERATION_S_STATUS: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ ELE_OPERATION_S_STATUS Dropdown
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
                  value: _eieOperationStatus,
                  decoration: InputDecoration(
                    labelText: 'EIE Operation Status',
                    hintText: 'Select EIE operation status',
                    prefixIcon: const Icon(Icons.router),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['ELE_OPERATION_S_STATUS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('ELE_OPERATION_S_STATUS', value);
                      setState(() {
                        _eieOperationStatus = value;
                        _dropdownDisplayValues['EIE_OPERATION_S_STATUS'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ EIE_OPERATION_S_STATUS: VID=$value → Display=$displayValue');
                      }
                    }
                  },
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
                'Breaker Photos',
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
                      '📸 ${_breakerPhotos.length} photo(s) attached',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Photo grid display
              if (_breakerPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _breakerPhotos.length,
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
                              _breakerPhotos[index],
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
    _breakerIdController.dispose();
    _breakerNameController.dispose();
    _breakingCapacityController.dispose();
    _makingCapacityController.dispose();
    _assetCodeController.dispose();
    _bayIdController.dispose();
    _bayNameController.dispose();
    _serialNumberController.dispose();
    _yomController.dispose();
    _docController.dispose();
    _highestSystemVoltageController.dispose();
    _operatingDcVoltageController.dispose();
    _ratedStimeWstCurrentController.dispose();
    _ratedStimeWstDurTimeController.dispose();
    _normalCurrentController.dispose();
    _ratedFillingGasPressureController.dispose();
    _ratedMaxGasPressureController.dispose();
    _ratedLockoutGasPressureController.dispose();
    _divisionCodeController.dispose();
    _sourceIdController.dispose();
    _geomController.dispose();
    super.dispose();
  }
}