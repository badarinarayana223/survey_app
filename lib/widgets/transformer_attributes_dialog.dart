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

/// ✅ Transformer Attributes Dialog with offline DB dropdowns and photo capture
class TransformerAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const TransformerAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<TransformerAttributesDialog> createState() =>
      _TransformerAttributesDialogState();
}

class _TransformerAttributesDialogState
    extends State<TransformerAttributesDialog> {
  // Controllers for all fields
  late TextEditingController _stationCodeController;
  late TextEditingController _transformerNameController;
  late TextEditingController _transformerIdController;
  late TextEditingController _transformerCapacityMvaController;
  late TextEditingController _impedanceRController;
  late TextEditingController _impedanceXController;
  late TextEditingController _assetCodeController;
  late TextEditingController _bayIdController;
  late TextEditingController _bayNameController;
  late TextEditingController _serialNumberController;
  late TextEditingController _pRatioController;
  late TextEditingController _seckyController;
  late TextEditingController _priGroundingController;
  late TextEditingController _secGroundingController;
  late TextEditingController _posZController;
  late TextEditingController _posXRController;
  late TextEditingController _zeroZController;
  late TextEditingController _zeroXRController;
  late TextEditingController _yomController;
  late TextEditingController _docController;
  late TextEditingController _ratedHvVoltageController;
  late TextEditingController _equipmentController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _sourceIdController;

  // Dropdown VID values
  late String? _make;
  late String? _transformerStatus;
  late String? _vectorGroup;
  late String? _appxVolOilLitr;
  late String? _phase;
  late String? _transformerCapacityMva;
  late String? _nIroFireProtSys;
  late String? _priGrounding;
  late String? _secGrounding;
  late String? _airCellConservatorTank;
  late String? _coolingType;
  late String? _inOutService;
  late String? _transformerVoltageClass;

  // ✅ Store display values immediately when dropdown is selected
  late final Map<String, String> _dropdownDisplayValues = {
    'MAKE': '',
    'TRANSFORMER_STATUS': '',
    'VECTOR_GROUP': '',
    'APRX_VOL_OIL_LTR': '',
    'PHASE': '',
    'TRANSFORMER_CAPACITY_MVA': '',
    'NITRO_FIRE_PROT_SYS': '',
    'PRIGROUNDING': '',
    'SECGROUNDING': '',
    'AIRCELL_CONSERVATOR_TANK': '',
    'COOLING_TYPE': '',
    'INOUTSERVICE': '',
    'TRANSFORMER_VOLTAGE_CLASS': '',
  };

  // ✅ Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _transformerPhotos = [];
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
    _transformerNameController = TextEditingController(
      text: widget.markerData.attributes?['TRANSFORMER_NAME'] ?? '',
    );
    _transformerIdController = TextEditingController(
      text: widget.markerData.attributes?['TRANSFORMER_ID'] ?? '',
    );
    _transformerCapacityMvaController = TextEditingController(
      text: widget.markerData.attributes?['TRANSFORMER_CAPACITY_MVA'] ?? '',
    );
    _impedanceRController = TextEditingController(
      text: widget.markerData.attributes?['IMPEDANCE_R'] ?? '',
    );
    _impedanceXController = TextEditingController(
      text: widget.markerData.attributes?['IMPEDANCE_X'] ?? '',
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
    _pRatioController = TextEditingController(
      text: widget.markerData.attributes?['P_RATIO'] ?? '',
    );
    _seckyController = TextEditingController(
      text: widget.markerData.attributes?['SECKY'] ?? '',
    );
    _priGroundingController = TextEditingController(
      text: widget.markerData.attributes?['PRIGROUNDING'] ?? '',
    );
    _secGroundingController = TextEditingController(
      text: widget.markerData.attributes?['SECGROUNDING'] ?? '',
    );
    _posZController = TextEditingController(
      text: widget.markerData.attributes?['POS_Z'] ?? '',
    );
    _posXRController = TextEditingController(
      text: widget.markerData.attributes?['POS_X_R'] ?? '',
    );
    _zeroZController = TextEditingController(
      text: widget.markerData.attributes?['ZERO_Z'] ?? '',
    );
    _zeroXRController = TextEditingController(
      text: widget.markerData.attributes?['ZERO_X_R'] ?? '',
    );
    _yomController = TextEditingController(
      text: widget.markerData.attributes?['YOM'] ?? '',
    );
    _docController = TextEditingController(
      text: widget.markerData.attributes?['DOC'] ?? '',
    );
    _ratedHvVoltageController = TextEditingController(
      text: widget.markerData.attributes?['RATED_HV_VOLTAGE'] ?? '',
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
    _transformerStatus = null;
    _vectorGroup = null;
    _appxVolOilLitr = null;
    _phase = null;
    _transformerCapacityMva = null;
    _nIroFireProtSys = null;
    _priGrounding = null;
    _secGrounding = null;
    _airCellConservatorTank = null;
    _coolingType = null;
    _inOutService = null;
    _transformerVoltageClass = null;
  }

  void _loadExistingPhotos() {
    if (widget.markerData.photos.isNotEmpty) {
      try {
        final base64Photos = widget.markerData.photos;
        if (kDebugMode) {
          print('📸 Loading ${base64Photos.length} photos from DB...');
        }

        setState(() {
          _transformerPhotos = base64Photos.map((photoMap) {
            final base64Data = photoMap['base64Data'] as String?;
            final fileType = photoMap['fileType'] as String? ?? 'jpg';

            if (base64Data == null || base64Data.isEmpty) return null;

            try {
              final bytes = base64Decode(base64Data);
              final tempFile = File(
                  '${Directory.systemTemp.path}/temp_transformer_${DateTime.now().millisecondsSinceEpoch}.$fileType');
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
          print('✅ Loaded ${_transformerPhotos.length} photos from Base64');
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

    for (int i = 0; i < _transformerPhotos.length; i++) {
      final file = _transformerPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_transformerPhotos.length}...');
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
        print('📦 Loading picklist options from OFFLINE DB for Transformer...');
      }

      final fields = {
        'MAKE': 'MAKE',
        'TRANSFORMER_STATUS': 'TRANSFORMER_STATUS',
        'VECTOR_GROUP': 'VECTOR_GROUP',
        'APRX_VOL_OIL_LTR': 'APRX_VOL_OIL_LTR',
        'PHASE': 'PHASE',
        'TRANSFORMER_CAPACITY_MVA': 'TRANSFORMER_CAPACITY_MVA',
        'NITRO_FIRE_PROT_SYS': 'NITRO_FIRE_PROT_SYS',
        'PRIGROUNDING': 'PRIGROUNDING',
        'SECGROUNDING': 'SECGROUNDING',
        'AIRCELL_CONSERVATOR_TANK': 'AIRCELL_CONSERVATOR_TANK',
        'COOLING_TYPE': 'COOLING_TYPE',
        'INOUTSERVICE': 'INOUTSERVICE',
        'TRANSFORMER_VOLTAGE_CLASS': 'TRANSFORMER_VOLTAGE_CLASS',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems = await _picklistService
              .getDropdownMenuItems('TRANSFORMER', field);
          items[field] = fieldItems;

          final vidMap =
          await _picklistService.getVidToValueMap('TRANSFORMER', field);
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
        print('✅ All picklist options loaded from offline DB for Transformer');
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
    final savedTransformerStatus =
    widget.markerData.attributes?['TRANSFORMER_STATUS'];
    final savedVectorGroup = widget.markerData.attributes?['VECTOR_GROUP'];
    final savedAppxVolOilLitr =
    widget.markerData.attributes?['APRX_VOL_OIL_LITR'];
    final savedPhase = widget.markerData.attributes?['PHASE'];
    final savedTransformerCapacityMva =
    widget.markerData.attributes?['TRANSFORMER_CAPACITY_MVA'];
    final savedNIroFireProtSys =
    widget.markerData.attributes?['NIRO_FIRE_PROT_SYS'];
    final savedPriGrounding = widget.markerData.attributes?['PRIGROUNDING'];
    final savedSecGrounding = widget.markerData.attributes?['SECGROUNDING'];
    final savedAirCellConservatorTank =
    widget.markerData.attributes?['AIRCELL_CONSERVATOR_TANK'];
    final savedCoolingType = widget.markerData.attributes?['COOLING_TYPE'];
    final savedInOutService = widget.markerData.attributes?['INOUTSERVICE'];
    final savedTransformerVoltageClass =
    widget.markerData.attributes?['TRANSFORMER_VOLTAGE_CLASS'];

    if (kDebugMode) {
      print('📥 Saved display values:');
    }
    if (kDebugMode) {
      print('   MAKE: "$savedMake"');
    }
    if (kDebugMode) {
      print('   TRANSFORMER_VOLTAGE_CLASS: "$savedTransformerVoltageClass"');
    }
    if (kDebugMode) {
      print('   TRANSFORMER_STATUS: "$savedTransformerStatus"');
    }

    // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching (same as Tower)
    // Note: saved attribute key is APRX_VOL_OIL_LITR but picklist key is APRX_VOL_OIL_LTR
    // Note: saved attribute key is NIRO_FIRE_PROT_SYS but picklist key is NITRO_FIRE_PROT_SYS
    _make = _getVidFromDisplayValue('MAKE', savedMake);
    _transformerStatus =
        _getVidFromDisplayValue('TRANSFORMER_STATUS', savedTransformerStatus);
    _vectorGroup = _getVidFromDisplayValue('VECTOR_GROUP', savedVectorGroup);
    _appxVolOilLitr =
        _getVidFromDisplayValue('APRX_VOL_OIL_LTR', savedAppxVolOilLitr);
    _phase = _getVidFromDisplayValue('PHASE', savedPhase);
    _transformerCapacityMva = _getVidFromDisplayValue(
        'TRANSFORMER_CAPACITY_MVA', savedTransformerCapacityMva);
    _nIroFireProtSys =
        _getVidFromDisplayValue('NITRO_FIRE_PROT_SYS', savedNIroFireProtSys);
    _priGrounding =
        _getVidFromDisplayValue('PRIGROUNDING', savedPriGrounding);
    _secGrounding =
        _getVidFromDisplayValue('SECGROUNDING', savedSecGrounding);
    _airCellConservatorTank = _getVidFromDisplayValue(
        'AIRCELL_CONSERVATOR_TANK', savedAirCellConservatorTank);
    _coolingType = _getVidFromDisplayValue('COOLING_TYPE', savedCoolingType);
    _inOutService =
        _getVidFromDisplayValue('INOUTSERVICE', savedInOutService);
    _transformerVoltageClass = _getVidFromDisplayValue(
        'TRANSFORMER_VOLTAGE_CLASS', savedTransformerVoltageClass);

    if (kDebugMode) {
      print('✅ Restored VIDs:');
    }
    if (kDebugMode) {
      print('   _make = $_make');
    }
    if (kDebugMode) {
      print('   _transformerVoltageClass = $_transformerVoltageClass');
    }
    if (kDebugMode) {
      print('   _transformerStatus = $_transformerStatus');
    }
    if (kDebugMode) {
      print('   _transformerCapacityMva = $_transformerCapacityMva');
    }
    if (kDebugMode) {
      print('   _vectorGroup = $_vectorGroup');
    }
    if (kDebugMode) {
      print('   _coolingType = $_coolingType');
    }
    if (kDebugMode) {
      print('   _phase = $_phase');
    }
    if (kDebugMode) {
      print('   _priGrounding = $_priGrounding');
    }
    if (kDebugMode) {
      print('   _secGrounding = $_secGrounding');
    }
    if (kDebugMode) {
      print('   _appxVolOilLitr = $_appxVolOilLitr');
    }
    if (kDebugMode) {
      print('   _nIroFireProtSys = $_nIroFireProtSys');
    }
    if (kDebugMode) {
      print('   _airCellConservatorTank = $_airCellConservatorTank');
    }
    if (kDebugMode) {
      print('   _inOutService = $_inOutService');
    }

    // ✅ Restore display values for reference (used when saving)
    _dropdownDisplayValues['MAKE'] = savedMake ?? '';
    _dropdownDisplayValues['TRANSFORMER_STATUS'] = savedTransformerStatus ?? '';
    _dropdownDisplayValues['VECTOR_GROUP'] = savedVectorGroup ?? '';
    _dropdownDisplayValues['APRX_VOL_OIL_LTR'] = savedAppxVolOilLitr ?? '';
    _dropdownDisplayValues['PHASE'] = savedPhase ?? '';
    _dropdownDisplayValues['TRANSFORMER_CAPACITY_MVA'] =
        savedTransformerCapacityMva ?? '';
    _dropdownDisplayValues['NITRO_FIRE_PROT_SYS'] = savedNIroFireProtSys ?? '';
    _dropdownDisplayValues['PRIGROUNDING'] = savedPriGrounding ?? '';
    _dropdownDisplayValues['SECGROUNDING'] = savedSecGrounding ?? '';
    _dropdownDisplayValues['AIRCELL_CONSERVATOR_TANK'] =
        savedAirCellConservatorTank ?? '';
    _dropdownDisplayValues['COOLING_TYPE'] = savedCoolingType ?? '';
    _dropdownDisplayValues['INOUTSERVICE'] = savedInOutService ?? '';
    _dropdownDisplayValues['TRANSFORMER_VOLTAGE_CLASS'] =
        savedTransformerVoltageClass ?? '';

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
          _transformerPhotos.add(File(persistentPath));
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
          _transformerPhotos.addAll(persistentPhotos);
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
      _transformerPhotos.removeAt(index);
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
          'transformer_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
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

  /// ✅ Save Transformer attributes to LOCAL DB ONLY
  Future<void> _saveAttributes() async {
    final errors = <String>[];

    if (_validateRequired(_stationCodeController.text, 'Station Code') !=
        null) {
      errors.add('Station Code is required');
    }
    if (_validateRequired(
        _transformerIdController.text, 'Transformer ID') !=
        null) {
      errors.add('Transformer ID is required');
    }
    if (_validateRequired(
        _transformerNameController.text, 'Transformer Name') !=
        null) {
      errors.add('Transformer Name is required');
    }
    if (_transformerVoltageClass == null ||
        _transformerVoltageClass!.isEmpty) {
      errors.add('Voltage Class is required');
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
        print('💾 SAVING TRANSFORMER ATTRIBUTES');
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
            '🔄 Converting ${_transformerPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      final attributes = {
        'STATION_CODE': _stationCodeController.text,
        'TRANSFORMER_NAME': _transformerNameController.text,
        'TRANSFORMER_ID': _transformerIdController.text,

        // ✅ Use DISPLAY VALUES (not VID)
        'TRANSFORMER_CAPACITY_MVA':
        _dropdownDisplayValues['TRANSFORMER_CAPACITY_MVA'] ?? '',
        'TRANSFORMER_VOLTAGE_CLASS':
        _dropdownDisplayValues['TRANSFORMER_VOLTAGE_CLASS'] ?? '',
        'TRANSFORMER_STATUS':
        _dropdownDisplayValues['TRANSFORMER_STATUS'] ?? '',
        'MAKE': _dropdownDisplayValues['MAKE'] ?? '',
        'VECTOR_GROUP': _dropdownDisplayValues['VECTOR_GROUP'] ?? '',
        'COOLING_TYPE': _dropdownDisplayValues['COOLING_TYPE'] ?? '',
        'PHASE': _dropdownDisplayValues['PHASE'] ?? '',
        'PRIGROUNDING': _dropdownDisplayValues['PRIGROUNDING'] ?? '',
        'SECGROUNDING': _dropdownDisplayValues['SECGROUNDING'] ?? '',
        'APRX_VOL_OIL_LITR': _dropdownDisplayValues['APRX_VOL_OIL_LTR'] ?? '',
        'NIRO_FIRE_PROT_SYS':
        _dropdownDisplayValues['NITRO_FIRE_PROT_SYS'] ?? '',
        'AIRCELL_CONSERVATOR_TANK':
        _dropdownDisplayValues['AIRCELL_CONSERVATOR_TANK'] ?? '',
        'INOUTSERVICE': _dropdownDisplayValues['INOUTSERVICE'] ?? '',

        // Text fields
        'IMPEDANCE_R': _impedanceRController.text,
        'IMPEDANCE_X': _impedanceXController.text,
        'ASSETCODE': _assetCodeController.text,
        'BAY_ID': _bayIdController.text,
        'BAY_NAME': _bayNameController.text,
        'SERIAL_NUMBER': _serialNumberController.text,
        'P_RATIO': _pRatioController.text,
        'SECKY': _seckyController.text,
        'POS_Z': _posZController.text,
        'POS_X_R': _posXRController.text,
        'ZERO_Z': _zeroZController.text,
        'ZERO_X_R': _zeroXRController.text,
        'YOM': _yomController.text,
        'DOC': _docController.text,
        'RATED_HV_VOLTAGE': _ratedHvVoltageController.text,
        'EQUIPMENT': _equipmentController.text,
        'DIVISION_CODE': _divisionCodeController.text,
        'SOURCE_ID': _sourceIdController.text,
      };

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('✅ Final attributes to be saved (dropdown fields):');
      }
      attributes.forEach((key, value) {
        if (key.contains('VOLTAGE') ||
            key.contains('CAPACITY') ||
            key.contains('STATUS') ||
            key.contains('MAKE') ||
            key.contains('VECTOR') ||
            key.contains('COOLING') ||
            key.contains('PHASE') ||
            key.contains('GROUNDING') ||
            key.contains('VOL') ||
            key.contains('FIRE') ||
            key.contains('TANK') ||
            key.contains('SERVICE')) {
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
                '✅ Transformer attributes saved locally\n⏳ Click sync to upload'),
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

  /// ✅ Delete Transformer
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Transformer removed from offline data'),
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
                  const Icon(Icons.electric_bolt,
                      color: Colors.deepOrange, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Transformer Details',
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
                controller: _transformerIdController,
                decoration: InputDecoration(
                  labelText: 'Transformer ID *',
                  hintText: 'e.g., TRF-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _transformerNameController,
                decoration: InputDecoration(
                  labelText: 'Transformer Name *',
                  hintText: 'e.g., Main Transformer',
                  prefixIcon: const Icon(Icons.label),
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

              // Capacity & Rating Section
              Text(
                'Capacity & Rating',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // ✅ TRANSFORMER_CAPACITY_MVA Dropdown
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
                  value: _transformerCapacityMva,
                  decoration: InputDecoration(
                    labelText: 'Transformer Capacity (MVA) *',
                    hintText: 'Select capacity',
                    prefixIcon: const Icon(Icons.trending_up),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['TRANSFORMER_CAPACITY_MVA'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue(
                          'TRANSFORMER_CAPACITY_MVA', value);
                      setState(() {
                        _transformerCapacityMva = value;
                        _dropdownDisplayValues['TRANSFORMER_CAPACITY_MVA'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ TRANSFORMER_CAPACITY_MVA: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 12),

              // ✅ TRANSFORMER_VOLTAGE_CLASS Dropdown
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
                  value: _transformerVoltageClass,
                  decoration: InputDecoration(
                    labelText: 'Voltage Class *',
                    hintText: 'Select voltage class',
                    prefixIcon: const Icon(Icons.flash_on),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['TRANSFORMER_VOLTAGE_CLASS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue(
                          'TRANSFORMER_VOLTAGE_CLASS', value);
                      setState(() {
                        _transformerVoltageClass = value;
                        _dropdownDisplayValues['TRANSFORMER_VOLTAGE_CLASS'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ TRANSFORMER_VOLTAGE_CLASS: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedHvVoltageController,
                decoration: InputDecoration(
                  labelText: 'Rated HV Voltage (kV)',
                  hintText: 'e.g., 33, 132, 400',
                  prefixIcon: const Icon(Icons.electrical_services),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Technical Specs Section
              Text(
                'Technical Specifications',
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
                    labelText: 'Make',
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
                  labelText: 'Year of Manufacture',
                  hintText: 'e.g., 2020',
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

              // ✅ VECTOR_GROUP Dropdown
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
                  value: _vectorGroup,
                  decoration: InputDecoration(
                    labelText: 'Vector Group',
                    hintText: 'Select vector group',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['VECTOR_GROUP'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('VECTOR_GROUP', value);
                      setState(() {
                        _vectorGroup = value;
                        _dropdownDisplayValues['VECTOR_GROUP'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ VECTOR_GROUP: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ COOLING_TYPE Dropdown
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
                  value: _coolingType,
                  decoration: InputDecoration(
                    labelText: 'Cooling Type',
                    hintText: 'Select cooling type',
                    prefixIcon: const Icon(Icons.ac_unit),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['COOLING_TYPE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('COOLING_TYPE', value);
                      setState(() {
                        _coolingType = value;
                        _dropdownDisplayValues['COOLING_TYPE'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ COOLING_TYPE: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 20),

              // Impedance Section
              Text(
                'Impedance Parameters',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _impedanceRController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Impedance R (Resistance)',
                  hintText: 'e.g., 0.05',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _impedanceXController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Impedance X (Reactance)',
                  hintText: 'e.g., 0.12',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _pRatioController,
                decoration: InputDecoration(
                  labelText: 'P Ratio',
                  hintText: 'e.g., 33/11',
                  prefixIcon: const Icon(Icons.calculate),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _posZController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Positive Z',
                  hintText: 'e.g., 0.15',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _posXRController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Positive X/R Ratio',
                  hintText: 'e.g., 2.4',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _zeroZController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Zero Z',
                  hintText: 'e.g., 0.35',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _zeroXRController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Zero X/R Ratio',
                  hintText: 'e.g., 2.0',
                  prefixIcon: const Icon(Icons.functions),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Grounding & Configuration Section
              Text(
                'Grounding & Configuration',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // ✅ PHASE Dropdown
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
                  value: _phase,
                  decoration: InputDecoration(
                    labelText: 'Phase',
                    hintText: 'Select phase',
                    prefixIcon: const Icon(Icons.electric_bolt),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['PHASE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue('PHASE', value);
                      setState(() {
                        _phase = value;
                        _dropdownDisplayValues['PHASE'] = displayValue;
                      });
                      if (kDebugMode) {
                        print('✅ PHASE: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ PRIGROUNDING Dropdown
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
                  value: _priGrounding,
                  decoration: InputDecoration(
                    labelText: 'Primary Grounding',
                    hintText: 'Select primary grounding',
                    prefixIcon: const Icon(Icons.cloud_download),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['PRIGROUNDING'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('PRIGROUNDING', value);
                      setState(() {
                        _priGrounding = value;
                        _dropdownDisplayValues['PRIGROUNDING'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ PRIGROUNDING: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ SECGROUNDING Dropdown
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
                  value: _secGrounding,
                  decoration: InputDecoration(
                    labelText: 'Secondary Grounding',
                    hintText: 'Select secondary grounding',
                    prefixIcon: const Icon(Icons.cloud_download),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['SECGROUNDING'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('SECGROUNDING', value);
                      setState(() {
                        _secGrounding = value;
                        _dropdownDisplayValues['SECGROUNDING'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ SECGROUNDING: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              TextField(
                controller: _seckyController,
                decoration: InputDecoration(
                  labelText: 'Secondary KV',
                  hintText: 'e.g., 11, 33',
                  prefixIcon: const Icon(Icons.electrical_services),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Bay & Status Section
              Text(
                'Bay & Status Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bayNameController,
                decoration: InputDecoration(
                  labelText: 'Bay Name',
                  hintText: 'e.g., TRF Bay-A',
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

              // ✅ TRANSFORMER_STATUS Dropdown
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
                  value: _transformerStatus,
                  decoration: InputDecoration(
                    labelText: 'Transformer Status',
                    hintText: 'Select status',
                    prefixIcon: const Icon(Icons.info),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['TRANSFORMER_STATUS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('TRANSFORMER_STATUS', value);
                      setState(() {
                        _transformerStatus = value;
                        _dropdownDisplayValues['TRANSFORMER_STATUS'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ TRANSFORMER_STATUS: VID=$value → Display=$displayValue');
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

              // ✅ APRX_VOL_OIL_LTR Dropdown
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
                  value: _appxVolOilLitr,
                  decoration: InputDecoration(
                    labelText: 'Approx Volume of Oil (Litre)',
                    hintText: 'Select oil volume',
                    prefixIcon: const Icon(Icons.water_drop),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['APRX_VOL_OIL_LTR'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('APRX_VOL_OIL_LTR', value);
                      setState(() {
                        _appxVolOilLitr = value;
                        _dropdownDisplayValues['APRX_VOL_OIL_LTR'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ APRX_VOL_OIL_LTR: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ NITRO_FIRE_PROT_SYS Dropdown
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
                  value: _nIroFireProtSys,
                  decoration: InputDecoration(
                    labelText: 'NIRO Fire Protection System',
                    hintText: 'Select fire protection system',
                    prefixIcon: const Icon(Icons.warning),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['NITRO_FIRE_PROT_SYS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('NITRO_FIRE_PROT_SYS', value);
                      setState(() {
                        _nIroFireProtSys = value;
                        _dropdownDisplayValues['NITRO_FIRE_PROT_SYS'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ NITRO_FIRE_PROT_SYS: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),

              // ✅ AIRCELL_CONSERVATOR_TANK Dropdown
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
                  value: _airCellConservatorTank,
                  decoration: InputDecoration(
                    labelText: 'Air Cell Conservator Tank',
                    hintText: 'Select conservator tank type',
                    prefixIcon: const Icon(Icons.storage),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['AIRCELL_CONSERVATOR_TANK'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue(
                          'AIRCELL_CONSERVATOR_TANK', value);
                      setState(() {
                        _airCellConservatorTank = value;
                        _dropdownDisplayValues['AIRCELL_CONSERVATOR_TANK'] =
                            displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ AIRCELL_CONSERVATOR_TANK: VID=$value → Display=$displayValue');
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
                'Transformer Photos',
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
                      '📸 ${_transformerPhotos.length} photo(s) attached',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (_transformerPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _transformerPhotos.length,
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
                              _transformerPhotos[index],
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
    _transformerNameController.dispose();
    _transformerIdController.dispose();
    _transformerCapacityMvaController.dispose();
    _impedanceRController.dispose();
    _impedanceXController.dispose();
    _assetCodeController.dispose();
    _bayIdController.dispose();
    _bayNameController.dispose();
    _serialNumberController.dispose();
    _pRatioController.dispose();
    _seckyController.dispose();
    _priGroundingController.dispose();
    _secGroundingController.dispose();
    _posZController.dispose();
    _posXRController.dispose();
    _zeroZController.dispose();
    _zeroXRController.dispose();
    _yomController.dispose();
    _docController.dispose();
    _ratedHvVoltageController.dispose();
    _equipmentController.dispose();
    _divisionCodeController.dispose();
    _sourceIdController.dispose();
    super.dispose();
  }
}