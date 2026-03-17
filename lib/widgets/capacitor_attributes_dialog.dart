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

/// ✅ Capacitor Bank Attributes Dialog with offline DB dropdowns and photo capture
class CapacitorBankAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const CapacitorBankAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<CapacitorBankAttributesDialog> createState() => _CapacitorBankAttributesDialogState();
}

class _CapacitorBankAttributesDialogState extends State<CapacitorBankAttributesDialog> {
  // Controllers for all fields
  late TextEditingController _stationCodeController;
  late TextEditingController _capacitorBankIdController;
  late TextEditingController _bayNameController;
  late TextEditingController _bayIdController;
  late TextEditingController _assetCodeController;
  late TextEditingController _typeCapacityController;
  late TextEditingController _serialNumberController;
  late TextEditingController _yomController;
  late TextEditingController _docController;
  late TextEditingController _ratedVoltageController;
  late TextEditingController _manufacturerTypeController;
  late TextEditingController _insulationLevelController;
  late TextEditingController _dielectricTypeController;
  late TextEditingController _typeOfImpregnantController;
  late TextEditingController _availableCapacityController;
  late TextEditingController _connectedCapacityController;
  late TextEditingController _bankReactivePowerCellController;
  late TextEditingController _totalNoCellsController;
  late TextEditingController _connectedNoCellsController;
  late TextEditingController _noOfEmptyCellsController;
  late TextEditingController _ratedCellCurrentController;
  late TextEditingController _ratedCellVoltageController;
  late TextEditingController _ratedCellCapacitanceController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _sourceIdController;

  // Dropdown VID values
  late String? _inOutService;
  late String? _status;
  late String? _switchingFixedCb;
  late String? _phase;
  late String? _make;
  late String? _voltageClass;
  late String? _shuntSeriesCb;

  // ✅ Store display values immediately when dropdown is selected
  late final Map<String, String> _dropdownDisplayValues = {
    'INOUTSERVICE': '',
    'STATUS': '',
    'SWITCHING_FIXED_CB': '',
    'PHASE': '',
    'MAKE': '',
    'VOLTAGE_CLASS': '',
    'SHUNT_SERIES_CB': '',
  };

  // ✅ Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _capacitorPhotos = [];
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
    _capacitorBankIdController = TextEditingController(
      text: widget.markerData.attributes?['CAPACITOR_BANK_ID'] ?? '',
    );
    _bayNameController = TextEditingController(
      text: widget.markerData.attributes?['BAY_NAME'] ?? '',
    );
    _bayIdController = TextEditingController(
      text: widget.markerData.attributes?['BAY_ID'] ?? '',
    );
    _assetCodeController = TextEditingController(
      text: widget.markerData.attributes?['ASSETCODE'] ?? '',
    );
    _typeCapacityController = TextEditingController(
      text: widget.markerData.attributes?['TYPE_OF_CAPACITOR_BANK'] ?? '',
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
    _ratedVoltageController = TextEditingController(
      text: widget.markerData.attributes?['RATED_DC_VOLTAGE'] ?? '',
    );
    _manufacturerTypeController = TextEditingController(
      text: widget.markerData.attributes?['MANUFACTURER_TYPE'] ?? '',
    );
    _insulationLevelController = TextEditingController(
      text: widget.markerData.attributes?['INSULATION_LEVEL'] ?? '',
    );
    _dielectricTypeController = TextEditingController(
      text: widget.markerData.attributes?['DIELECTRIC_TYPE'] ?? '',
    );
    _typeOfImpregnantController = TextEditingController(
      text: widget.markerData.attributes?['TYPE_OF_IMPREGNANT'] ?? '',
    );
    _availableCapacityController = TextEditingController(
      text: widget.markerData.attributes?['AVAILABLE_CAPACITY'] ?? '',
    );
    _connectedCapacityController = TextEditingController(
      text: widget.markerData.attributes?['CONNECTED_CAPACITY'] ?? '',
    );
    _bankReactivePowerCellController = TextEditingController(
      text: widget.markerData.attributes?['RATED_REACTIVE_POWER_CELL'] ?? '',
    );
    _totalNoCellsController = TextEditingController(
      text: widget.markerData.attributes?['TOTAL_NO_OF_CELLS'] ?? '',
    );
    _connectedNoCellsController = TextEditingController(
      text: widget.markerData.attributes?['CONNECTED_NO_OF_CELLS'] ?? '',
    );
    _noOfEmptyCellsController = TextEditingController(
      text: widget.markerData.attributes?['NO_OF_FAULTY_CELLS'] ?? '',
    );
    _ratedCellCurrentController = TextEditingController(
      text: widget.markerData.attributes?['RATED_CELL_CURRENT'] ?? '',
    );
    _ratedCellVoltageController = TextEditingController(
      text: widget.markerData.attributes?['RATED_CELL_IN_VOLTAGE'] ?? '',
    );
    _ratedCellCapacitanceController = TextEditingController(
      text: widget.markerData.attributes?['RATED_CELL_CAPACITANCE'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DIVISION_CODE'] ?? '',
    );
    _sourceIdController = TextEditingController(
      text: widget.markerData.attributes?['SOURCE_ID'] ?? '',
    );
  }

  void _initializeDropdowns() {
    _inOutService = null;
    _status = null;
    _switchingFixedCb = null;
    _phase = null;
    _make = null;
    _voltageClass = null;
    _shuntSeriesCb = null;
  }

  void _loadExistingPhotos() {
    if (widget.markerData.photos.isNotEmpty) {
      try {
        final base64Photos = widget.markerData.photos;

        if (kDebugMode) {
          print('📸 Loading ${base64Photos.length} photos from DB...');
        }

        setState(() {
          _capacitorPhotos = base64Photos.map((photoMap) {
            final base64Data = photoMap['base64Data'] as String?;
            final fileType = photoMap['fileType'] as String? ?? 'jpg';

            if (base64Data == null || base64Data.isEmpty) {
              return null;
            }

            try {
              final bytes = base64Decode(base64Data);
              final tempFile = File(
                  '${Directory.systemTemp.path}/temp_capacitor_${DateTime.now().millisecondsSinceEpoch}.$fileType'
              );
              tempFile.writeAsBytesSync(bytes);
              return tempFile;
            } catch (e) {
              if (kDebugMode) {
                print('⚠️ Error creating temp file: $e');
              }
              return null;
            }
          })
              .whereType<File>()
              .toList();
        });

        if (kDebugMode) {
          print('✅ Loaded ${_capacitorPhotos.length} photos from Base64');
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

    for (int i = 0; i < _capacitorPhotos.length; i++) {
      final file = _capacitorPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_capacitorPhotos.length}...');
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
        print('✅ Photo ${i + 1} converted: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB');
      }
    }

    return photoDataList;
  }

  /// ✅ Load picklist options from OFFLINE DATABASE ONLY
  Future<void> _loadPickListOptions() async {
    try {
      setState(() => _isLoadingDropdowns = true);
      if (kDebugMode) {
        print('📦 Loading picklist options from OFFLINE DB for Capacitor Bank...');
      }

      final fields = {
        'INOUTSERVICE': 'INOUTSERVICE',
        'STATUS': 'STATUS',
        'SWITCHING_FIXED_CB': 'SWITCHING_FIXED_CB',
        'PHASE': 'PHASE',
        'MAKE': 'MAKE',
        'VOLTAGE_CLASS': 'VOLTAGE_CLASS',
        'SHUNT_SERIES_CB': 'SHUNT_SERIES_CB',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems =
          await _picklistService.getDropdownMenuItems('CAPACITOR_BANK', field);
          items[field] = fieldItems;

          final vidMap =
          await _picklistService.getVidToValueMap('CAPACITOR_BANK', field);
          vidMaps[field] = vidMap;

          if (kDebugMode) {
            print('✅ Loaded $field: ${fieldItems.length} items from offline DB');
          }

          // ✅ DEBUG: Print VID → Display mapping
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
        print('✅ All picklist options loaded from offline DB for Capacitor Bank');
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

  /// ✅ Restore saved values AFTER picklists are loaded
  void _restoreSavedDropdownValues() {
    if (kDebugMode) {
      print('🔄 Restoring saved dropdown values...');
    }

    final savedInOutService = widget.markerData.attributes?['INOUTSERVICE'];
    final savedStatus = widget.markerData.attributes?['STATUS'];
    final savedSwitchingFixedCb = widget.markerData.attributes?['SWITCHING_FIXED_CB'];
    final savedPhase = widget.markerData.attributes?['PHASE'];
    final savedMake = widget.markerData.attributes?['MAKE'];
    final savedVoltageClass = widget.markerData.attributes?['VOLTAGE_CLASS'];
    final savedShuntSeriesCb = widget.markerData.attributes?['SHUNT_SERIES_CB'];

    if (kDebugMode) {
      print('📝 Saved values from attributes:');
    }
    if (kDebugMode) {
      print('   VOLTAGE_CLASS: "$savedVoltageClass"');
    }
    if (kDebugMode) {
      print('   MAKE: "$savedMake"');
    }

    // ✅ INOUTSERVICE
    if (savedInOutService != null &&
        _dropdownItems['INOUTSERVICE']?.any((item) => item.value == savedInOutService) == true) {
      _inOutService = savedInOutService;
    } else if (_dropdownItems['INOUTSERVICE']?.isNotEmpty == true) {
      _inOutService = _dropdownItems['INOUTSERVICE']?[0].value;
    }

    // ✅ STATUS
    if (savedStatus != null &&
        _dropdownItems['STATUS']?.any((item) => item.value == savedStatus) == true) {
      _status = savedStatus;
    } else if (_dropdownItems['STATUS']?.isNotEmpty == true) {
      _status = _dropdownItems['STATUS']?[0].value;
    }

    // ✅ SWITCHING_FIXED_CB
    if (savedSwitchingFixedCb != null &&
        _dropdownItems['SWITCHING_FIXED_CB']?.any((item) => item.value == savedSwitchingFixedCb) == true) {
      _switchingFixedCb = savedSwitchingFixedCb;
    } else if (_dropdownItems['SWITCHING_FIXED_CB']?.isNotEmpty == true) {
      _switchingFixedCb = _dropdownItems['SWITCHING_FIXED_CB']?[0].value;
    }

    // ✅ PHASE
    if (savedPhase != null &&
        _dropdownItems['PHASE']?.any((item) => item.value == savedPhase) == true) {
      _phase = savedPhase;
    } else if (_dropdownItems['PHASE']?.isNotEmpty == true) {
      _phase = _dropdownItems['PHASE']?[0].value;
    }

    // ✅ MAKE
    if (savedMake != null &&
        _dropdownItems['MAKE']?.any((item) => item.value == savedMake) == true) {
      _make = savedMake;
    } else if (_dropdownItems['MAKE']?.isNotEmpty == true) {
      _make = _dropdownItems['MAKE']?[0].value;
    }

    // ✅ VOLTAGE_CLASS
    if (savedVoltageClass != null &&
        _dropdownItems['VOLTAGE_CLASS']?.any((item) => item.value == savedVoltageClass) == true) {
      _voltageClass = savedVoltageClass;
    } else if (_dropdownItems['VOLTAGE_CLASS']?.isNotEmpty == true) {
      _voltageClass = _dropdownItems['VOLTAGE_CLASS']?[0].value;
    }

    // ✅ SHUNT_SERIES_CB
    if (savedShuntSeriesCb != null &&
        _dropdownItems['SHUNT_SERIES_CB']?.any((item) => item.value == savedShuntSeriesCb) == true) {
      _shuntSeriesCb = savedShuntSeriesCb;
    } else if (_dropdownItems['SHUNT_SERIES_CB']?.isNotEmpty == true) {
      _shuntSeriesCb = _dropdownItems['SHUNT_SERIES_CB']?[0].value;
    }

    // ✅ Restore display values
    if (kDebugMode) {
      print('');
    }
    if (kDebugMode) {
      print('📝 Restoring display values from saved attributes:');
    }
    _dropdownDisplayValues['INOUTSERVICE'] = savedInOutService ?? '';
    _dropdownDisplayValues['STATUS'] = savedStatus ?? '';
    _dropdownDisplayValues['SWITCHING_FIXED_CB'] = savedSwitchingFixedCb ?? '';
    _dropdownDisplayValues['PHASE'] = savedPhase ?? '';
    _dropdownDisplayValues['MAKE'] = savedMake ?? '';
    _dropdownDisplayValues['VOLTAGE_CLASS'] = savedVoltageClass ?? '';
    _dropdownDisplayValues['SHUNT_SERIES_CB'] = savedShuntSeriesCb ?? '';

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
        final persistentPath = await _copyPhotoToPersistentStorage(File(photo.path));
        setState(() {
          _capacitorPhotos.add(File(persistentPath));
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
          final persistentPath = await _copyPhotoToPersistentStorage(File(image.path));
          if (kDebugMode) {
            print('  ✅ Saved: $persistentPath');
          }
          persistentPhotos.add(File(persistentPath));
        }

        setState(() {
          _capacitorPhotos.addAll(persistentPhotos);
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
      _capacitorPhotos.removeAt(index);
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
      final fileName = 'capacitor_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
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

  /// ✅ Save capacitor bank attributes to LOCAL DB ONLY
  Future<void> _saveAttributes() async {
    final errors = <String>[];

    if (_validateRequired(_stationCodeController.text, 'Station Code') != null) {
      errors.add('Station Code is required');
    }
    if (_validateRequired(_capacitorBankIdController.text, 'Capacitor Bank ID') != null) {
      errors.add('Capacitor Bank ID is required');
    }
    if (_validateRequired(_bayNameController.text, 'Bay Name') != null) {
      errors.add('Bay Name is required');
    }
    if (_validateRequired(_assetCodeController.text, 'Asset Code') != null) {
      errors.add('Asset Code is required');
    }
    if (_voltageClass == null || _voltageClass!.isEmpty) {
      errors.add('Voltage Class is required');
    }
    if (_make == null || _make!.isEmpty) {
      errors.add('Make is required');
    }
    if (_validateNumber(_typeCapacityController.text, 'Type of Capacitor Bank') != null) {
      errors.add('Type of Capacitor Bank is required and must be a number');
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
        print('💾 SAVING CAPACITOR BANK ATTRIBUTES');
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
        print('🔄 Converting ${_capacitorPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      final attributes = {
        'STATION_CODE': _stationCodeController.text,
        'CAPACITOR_BANK_ID': _capacitorBankIdController.text,
        'BAY_NAME': _bayNameController.text,
        'BAY_ID': _bayIdController.text,
        'ASSETCODE': _assetCodeController.text,
        'TYPE_OF_CAPACITOR_BANK': _typeCapacityController.text,

        // ✅ Use DISPLAY VALUES (not VID)
        'VOLTAGE_CLASS': _dropdownDisplayValues['VOLTAGE_CLASS'] ?? '',
        'MAKE': _dropdownDisplayValues['MAKE'] ?? '',
        'STATUS': _dropdownDisplayValues['STATUS'] ?? '',
        'INOUTSERVICE': _dropdownDisplayValues['INOUTSERVICE'] ?? '',
        'PHASE': _dropdownDisplayValues['PHASE'] ?? '',
        'SWITCHING_FIXED_CB': _dropdownDisplayValues['SWITCHING_FIXED_CB'] ?? '',
        'SHUNT_SERIES_CB': _dropdownDisplayValues['SHUNT_SERIES_CB'] ?? '',

        'SERIAL_NUMBER': _serialNumberController.text,
        'YOM': _yomController.text,
        'DOC': _docController.text,
        'RATED_DC_VOLTAGE': _ratedVoltageController.text,
        'MANUFACTURER_TYPE': _manufacturerTypeController.text,
        'INSULATION_LEVEL': _insulationLevelController.text,
        'DIELECTRIC_TYPE': _dielectricTypeController.text,
        'TYPE_OF_IMPREGNANT': _typeOfImpregnantController.text,
        'AVAILABLE_CAPACITY': _availableCapacityController.text,
        'CONNECTED_CAPACITY': _connectedCapacityController.text,
        'RATED_REACTIVE_POWER_CELL': _bankReactivePowerCellController.text,
        'TOTAL_NO_OF_CELLS': _totalNoCellsController.text,
        'CONNECTED_NO_OF_CELLS': _connectedNoCellsController.text,
        'NO_OF_FAULTY_CELLS': _noOfEmptyCellsController.text,
        'RATED_CELL_CURRENT': _ratedCellCurrentController.text,
        'RATED_CELL_IN_VOLTAGE': _ratedCellVoltageController.text,
        'RATED_CELL_CAPACITANCE': _ratedCellCapacitanceController.text,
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
        if (key.contains('VOLTAGE') || key.contains('MAKE') ||
            key.contains('STATUS') || key.contains('INOUT') ||
            key.contains('PHASE') || key.contains('SWITCHING') ||
            key.contains('SHUNT')) {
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
            content: Text('✅ Capacitor Bank attributes saved locally\n⏳ Click sync to upload'),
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

  /// ✅ Delete capacitor bank
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Capacitor Bank removed from offline data'),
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
                  const Icon(Icons.electrical_services, color: Colors.purple, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Capacitor Bank Details',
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
                controller: _capacitorBankIdController,
                decoration: InputDecoration(
                  labelText: 'Capacitor Bank ID *',
                  hintText: 'e.g., CAP-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bayNameController,
                decoration: InputDecoration(
                  labelText: 'Bay Name *',
                  hintText: 'e.g., Capacitor Bay-A',
                  prefixIcon: const Icon(Icons.room),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bayIdController,
                decoration: InputDecoration(
                  labelText: 'Bay ID',
                  hintText: 'e.g., BAY-01',
                  prefixIcon: const Icon(Icons.numbers),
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

              // Voltage & Classification Section
              Text(
                'Voltage & Classification',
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
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['VOLTAGE_CLASS'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue = _getDisplayValue('VOLTAGE_CLASS', value);
                      setState(() {
                        _voltageClass = value;
                        _dropdownDisplayValues['VOLTAGE_CLASS'] = displayValue;
                      });
                      if (kDebugMode) {
                        print('✅ VOLTAGE_CLASS: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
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
                controller: _typeCapacityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Type of Capacitor Bank *',
                  hintText: 'e.g., 100',
                  prefixIcon: const Icon(Icons.trending_up),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedVoltageController,
                decoration: InputDecoration(
                  labelText: 'Rated DC Voltage (V)',
                  hintText: 'e.g., 12000',
                  prefixIcon: const Icon(Icons.electrical_services),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _availableCapacityController,
                decoration: InputDecoration(
                  labelText: 'Available Capacity (MVAR)',
                  hintText: 'e.g., 100',
                  prefixIcon: const Icon(Icons.show_chart),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _connectedCapacityController,
                decoration: InputDecoration(
                  labelText: 'Connected Capacity (MVAR)',
                  hintText: 'e.g., 90',
                  prefixIcon: const Icon(Icons.link),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bankReactivePowerCellController,
                decoration: InputDecoration(
                  labelText: 'Rated Reactive Power (Cell)',
                  hintText: 'e.g., 2.5',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Cell Information Section
              Text(
                'Cell Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _totalNoCellsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Total No. of Cells',
                  hintText: 'e.g., 40',
                  prefixIcon: const Icon(Icons.grid_3x3),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _connectedNoCellsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Connected No. of Cells',
                  hintText: 'e.g., 38',
                  prefixIcon: const Icon(Icons.grid_on),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _noOfEmptyCellsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'No. of Faulty Cells',
                  hintText: 'e.g., 2',
                  prefixIcon: const Icon(Icons.remove_circle_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedCellCurrentController,
                decoration: InputDecoration(
                  labelText: 'Rated Cell Current (A)',
                  hintText: 'e.g., 40',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedCellVoltageController,
                decoration: InputDecoration(
                  labelText: 'Rated Cell In Voltage (V)',
                  hintText: 'e.g., 440',
                  prefixIcon: const Icon(Icons.electrical_services),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _ratedCellCapacitanceController,
                decoration: InputDecoration(
                  labelText: 'Rated Cell Capacitance (uF)',
                  hintText: 'e.g., 2.5',
                  prefixIcon: const Icon(Icons.sensors),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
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
              DropdownButtonFormField<String?>(
                value: _make,
                decoration: InputDecoration(
                  labelText: 'Make *',
                  hintText: 'Select make',
                  prefixIcon: const Icon(Icons.build),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _serialNumberController,
                decoration: InputDecoration(
                  labelText: 'Serial Number',
                  hintText: 'e.g., SN-12345678',
                  prefixIcon: const Icon(Icons.numbers),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _yomController,
                decoration: InputDecoration(
                  labelText: 'Year of Manufacture (YOM)',
                  hintText: 'e.g., 2020',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _docController,
                decoration: InputDecoration(
                  labelText: 'Date of Commission (DOC)',
                  hintText: 'YYYY-MM-DD',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _manufacturerTypeController,
                decoration: InputDecoration(
                  labelText: 'Manufacturer Type',
                  hintText: 'e.g., Dry Type, Oil Filled',
                  prefixIcon: const Icon(Icons.info),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _insulationLevelController,
                decoration: InputDecoration(
                  labelText: 'Insulation Level',
                  hintText: 'e.g., Level 1, Level 2',
                  prefixIcon: const Icon(Icons.security),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _dielectricTypeController,
                decoration: InputDecoration(
                  labelText: 'Dielectric Type',
                  hintText: 'e.g., Paper, Synthetic',
                  prefixIcon: const Icon(Icons.water_drop),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _typeOfImpregnantController,
                decoration: InputDecoration(
                  labelText: 'Type of Impregnant',
                  hintText: 'e.g., Wax, Resin',
                  prefixIcon: const Icon(Icons.opacity),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Status & Operation Section
              Text(
                'Status & Operation',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // ✅ STATUS Dropdown
              DropdownButtonFormField<String?>(
                value: _status,
                decoration: InputDecoration(
                  labelText: 'Status',
                  hintText: 'Select status',
                  prefixIcon: const Icon(Icons.info),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['STATUS'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue = _getDisplayValue('STATUS', value);
                    setState(() {
                      _status = value;
                      _dropdownDisplayValues['STATUS'] = displayValue;
                    });
                    if (kDebugMode) {
                      print('✅ STATUS: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // ✅ INOUTSERVICE Dropdown
              DropdownButtonFormField<String?>(
                value: _inOutService,
                decoration: InputDecoration(
                  labelText: 'In/Out of Service',
                  hintText: 'Select service status',
                  prefixIcon: const Icon(Icons.power_settings_new),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['INOUTSERVICE'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue = _getDisplayValue('INOUTSERVICE', value);
                    setState(() {
                      _inOutService = value;
                      _dropdownDisplayValues['INOUTSERVICE'] = displayValue;
                    });
                    if (kDebugMode) {
                      print('✅ INOUTSERVICE: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // ✅ PHASE Dropdown
              DropdownButtonFormField<String?>(
                value: _phase,
                decoration: InputDecoration(
                  labelText: 'Phase',
                  hintText: 'Select phase',
                  prefixIcon: const Icon(Icons.electric_bolt),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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

              // ✅ SWITCHING_FIXED_CB Dropdown
              DropdownButtonFormField<String?>(
                value: _switchingFixedCb,
                decoration: InputDecoration(
                  labelText: 'Switching Fixed CB',
                  hintText: 'Select option',
                  prefixIcon: const Icon(Icons.toggle_on),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['SWITCHING_FIXED_CB'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue = _getDisplayValue('SWITCHING_FIXED_CB', value);
                    setState(() {
                      _switchingFixedCb = value;
                      _dropdownDisplayValues['SWITCHING_FIXED_CB'] = displayValue;
                    });
                    if (kDebugMode) {
                      print('✅ SWITCHING_FIXED_CB: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // ✅ SHUNT_SERIES_CB Dropdown
              DropdownButtonFormField<String?>(
                value: _shuntSeriesCb,
                decoration: InputDecoration(
                  labelText: 'Shunt/Series CB',
                  hintText: 'Select type',
                  prefixIcon: const Icon(Icons.share),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['SHUNT_SERIES_CB'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue = _getDisplayValue('SHUNT_SERIES_CB', value);
                    setState(() {
                      _shuntSeriesCb = value;
                      _dropdownDisplayValues['SHUNT_SERIES_CB'] = displayValue;
                    });
                    if (kDebugMode) {
                      print('✅ SHUNT_SERIES_CB: VID=$value → Display=$displayValue');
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
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // ✅ Photo Section
              Text(
                'Capacitor Bank Photos',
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
                    onPressed: _isLoadingPhotos ? null : _capturePhotoFromCamera,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Capture'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoadingPhotos ? null : _pickPhotosFromGallery,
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
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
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
                      '📸 ${_capacitorPhotos.length} photo(s) attached',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Photo grid display
              if (_capacitorPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _capacitorPhotos.length,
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
                              _capacitorPhotos[index],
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
    _capacitorBankIdController.dispose();
    _bayNameController.dispose();
    _bayIdController.dispose();
    _assetCodeController.dispose();
    _typeCapacityController.dispose();
    _serialNumberController.dispose();
    _yomController.dispose();
    _docController.dispose();
    _ratedVoltageController.dispose();
    _manufacturerTypeController.dispose();
    _insulationLevelController.dispose();
    _dielectricTypeController.dispose();
    _typeOfImpregnantController.dispose();
    _availableCapacityController.dispose();
    _connectedCapacityController.dispose();
    _bankReactivePowerCellController.dispose();
    _totalNoCellsController.dispose();
    _connectedNoCellsController.dispose();
    _noOfEmptyCellsController.dispose();
    _ratedCellCurrentController.dispose();
    _ratedCellVoltageController.dispose();
    _ratedCellCapacitanceController.dispose();
    _divisionCodeController.dispose();
    _sourceIdController.dispose();
    super.dispose();
  }
}