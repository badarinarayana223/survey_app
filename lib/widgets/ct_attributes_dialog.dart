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

/// ✅ CT (Current Transformer) Attributes Dialog with offline DB dropdowns and photo capture
class CTAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const CTAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<CTAttributesDialog> createState() => _CTAttributesDialogState();
}

class _CTAttributesDialogState extends State<CTAttributesDialog> {
  // Controllers for all fields
  late TextEditingController _substationCodeController;
  late TextEditingController _bayIdController;
  late TextEditingController _bayNameController;
  late TextEditingController _currentTransformerIdController;
  late TextEditingController _highestSystemVoltageController;
  late TextEditingController _availableCTRatiosController;
  late TextEditingController _connectedCTRatiosController;
  late TextEditingController _rtdStimeVthstndCurrentDurController;
  late TextEditingController _rtdStimeVthstndCurrentController;
  late TextEditingController _noCoresController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _sourceIdController;
  late TextEditingController _voltageController;

  // Dropdown VID values
  late String? _isCtOrNct;
  late String? _inOutService;
  late String? _noOfCores;

  // ✅ Store display values immediately when dropdown is selected
  late final Map<String, String> _dropdownDisplayValues = {
    'IS_CT_OR_NCT': '',
    'IN_OUT_SERVICE': '',
    'NO_OF_CORES': '',
  };

  // ✅ Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _ctPhotos = [];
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
    _substationCodeController = TextEditingController(
      text: widget.markerData.attributes?['SUBSTAION_CODE'] ?? '',
    );
    _voltageController = TextEditingController(
      text: widget.markerData.attributes?['VOLTAGE_CLASS'] ?? '',
    );


    _bayIdController = TextEditingController(
      text: widget.markerData.attributes?['BAY_ID'] ?? '',
    );
    _bayNameController = TextEditingController(
      text: widget.markerData.attributes?['BAY_NAME'] ?? '',
    );
    _currentTransformerIdController = TextEditingController(
      text: widget.markerData.attributes?['CURRENT_TRANSFORMER_ID'] ?? '',
    );
    _highestSystemVoltageController = TextEditingController(
      text: widget.markerData.attributes?['HIGHEST_SYSTEM_VOLTAGE'] ?? '',
    );
    _availableCTRatiosController = TextEditingController(
      text: widget.markerData.attributes?['AVAILABLE_CT_RATIOS'] ?? '',
    );
    _connectedCTRatiosController = TextEditingController(
      text: widget.markerData.attributes?['CONNECTED_CT_RATIOS'] ?? '',
    );
    _rtdStimeVthstndCurrentDurController = TextEditingController(
      text: widget.markerData.attributes?['RTD_STIME_VTHSTND_CURRENT_DUR'] ?? '',
    );
    _rtdStimeVthstndCurrentController = TextEditingController(
      text: widget.markerData.attributes?['RTD_STIME_VTHSTND_CURRENT'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DIVISION_CODE'] ?? '',
    );
    _sourceIdController = TextEditingController(
      text: widget.markerData.attributes?['SOURCE_ID'] ?? '',
    );
  }

  void _initializeDropdowns() {
    _isCtOrNct = null;
    _inOutService = null;
    _noOfCores = null;
  }

  void _loadExistingPhotos() {
    if (widget.markerData.photos != null &&
        widget.markerData.photos!.isNotEmpty) {
      try {
        final base64Photos = widget.markerData.photos!;
        if (kDebugMode) {
          print('📸 Loading ${base64Photos.length} photos from DB...');
        }

        setState(() {
          _ctPhotos = base64Photos.map((photoMap) {
            final base64Data =
            photoMap is Map ? photoMap['base64Data'] as String? : null;
            final fileType = photoMap is Map
                ? (photoMap['fileType'] as String? ?? 'jpg')
                : 'jpg';

            if (base64Data == null || base64Data.isEmpty) return null;

            try {
              final bytes = base64Decode(base64Data);
              final tempFile = File(
                  '${Directory.systemTemp.path}/temp_ct_${DateTime.now().millisecondsSinceEpoch}.$fileType');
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
          print('✅ Loaded ${_ctPhotos.length} photos from Base64');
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

    for (int i = 0; i < _ctPhotos.length; i++) {
      final file = _ctPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_ctPhotos.length}...');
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
        print('📦 Loading picklist options from OFFLINE DB for CT...');
      }

      final fields = {
        'IS_CT_OR_NCT': 'IS_CT_OR_NCT',
        'IN_OUT_SERVICE': 'IN_OUT_SERVICE',
        'NO_OF_CORES': 'NO_OF_CORES',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems =
          await _picklistService.getDropdownMenuItems('CT', field);
          items[field] = fieldItems;

          final vidMap =
          await _picklistService.getVidToValueMap('CT', field);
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
        print('✅ All picklist options loaded from offline DB for CT');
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

    final savedIsCtOrNct = widget.markerData.attributes?['IS_CT_OR_NCT'];
    final savedInOutService = widget.markerData.attributes?['IN_OUT_SERVICE'];
    final savedNoOfCores = widget.markerData.attributes?['NO_OF_CORES'];

    if (kDebugMode) {
      print('📥 Saved display values:');
    }
    if (kDebugMode) {
      print('   IS_CT_OR_NCT: "$savedIsCtOrNct"');
    }
    if (kDebugMode) {
      print('   IN_OUT_SERVICE: "$savedInOutService"');
    }
    if (kDebugMode) {
      print('   NO_OF_CORES: "$savedNoOfCores"');
    }

    // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching (same as Tower)
    _isCtOrNct = _getVidFromDisplayValue('IS_CT_OR_NCT', savedIsCtOrNct);
    _inOutService = _getVidFromDisplayValue('IN_OUT_SERVICE', savedInOutService);
    _noOfCores = _getVidFromDisplayValue('NO_OF_CORES', savedNoOfCores);

    if (kDebugMode) {
      print('✅ Restored VIDs:');
    }
    if (kDebugMode) {
      print('   _isCtOrNct = $_isCtOrNct');
    }
    if (kDebugMode) {
      print('   _inOutService = $_inOutService');
    }
    if (kDebugMode) {
      print('   _noOfCores = $_noOfCores');
    }

    // ✅ Restore display values for reference (used when saving)
    _dropdownDisplayValues['IS_CT_OR_NCT'] = savedIsCtOrNct ?? '';
    _dropdownDisplayValues['IN_OUT_SERVICE'] = savedInOutService ?? '';
    _dropdownDisplayValues['NO_OF_CORES'] = savedNoOfCores ?? '';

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
          _ctPhotos.add(File(persistentPath));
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
          _ctPhotos.addAll(persistentPhotos);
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
      _ctPhotos.removeAt(index);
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
          'ct_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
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

  /// ✅ Save CT attributes to LOCAL DB ONLY
  Future<void> _saveAttributes() async {
    final errors = <String>[];

    if (_validateRequired(
        _substationCodeController.text, 'Substation Code') !=
        null) {
      errors.add('Substation Code is required');
    }
    if (_validateRequired(
        _voltageController.text, 'Voltage Class') !=
        null) {
      errors.add('Voltage Class is required');
    }


    if (_validateRequired(_bayNameController.text, 'Bay Name') != null) {
      errors.add('Bay Name is required');
    }
    if (_validateRequired(
        _currentTransformerIdController.text, 'CT ID') !=
        null) {
      errors.add('CT ID is required');
    }
    if (_isCtOrNct == null || _isCtOrNct!.isEmpty) {
      errors.add('CT/NCT Type is required');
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
        print('💾 SAVING CT ATTRIBUTES');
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
        print('🔄 Converting ${_ctPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      final attributes = {
        'SUBSTAION_CODE': _substationCodeController.text,
        'BAY_ID': _bayIdController.text,
        'BAY_NAME': _bayNameController.text,
        'CURRENT_TRANSFORMER_ID': _currentTransformerIdController.text,
        'VOLTAGE_CLASS': _voltageController.text,

        // ✅ Use DISPLAY VALUES (not VID)

        'IS_CT_OR_NCT': _dropdownDisplayValues['IS_CT_OR_NCT'] ?? '',
        'IN_OUT_SERVICE': _dropdownDisplayValues['IN_OUT_SERVICE'] ?? '',
        'NO_OF_CORES': _dropdownDisplayValues['NO_OF_CORES'] ?? '',

        'HIGHEST_SYSTEM_VOLTAGE': _highestSystemVoltageController.text,
        'AVAILABLE_CT_RATIOS': _availableCTRatiosController.text,
        'CONNECTED_CT_RATIOS': _connectedCTRatiosController.text,
        'RTD_STIME_VTHSTND_CURRENT_DUR':
        _rtdStimeVthstndCurrentDurController.text,
        'RTD_STIME_VTHSTND_CURRENT': _rtdStimeVthstndCurrentController.text,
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
        if (key.contains('CT') ||
            key.contains('SERVICE') ||
            key.contains('CORES')) {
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
                '✅ CT attributes saved locally\n⏳ Click sync to upload'),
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

  /// ✅ Delete CT
  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ CT removed from offline data'),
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
                  const Icon(Icons.transform, color: Colors.blue, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'CT (Current Transformer) Details',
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
                controller: _substationCodeController,
                decoration: InputDecoration(
                  labelText: 'Substation Code *',
                  hintText: 'e.g., STN-001',
                  prefixIcon: const Icon(Icons.location_city),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _currentTransformerIdController,
                decoration: InputDecoration(
                  labelText: 'CT ID *',
                  hintText: 'e.g., CT-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _bayNameController,
                decoration: InputDecoration(
                  labelText: 'Bay Name *',
                  hintText: 'e.g., CT Bay-A',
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
              const SizedBox(height: 20),



              // Voltage & System Section
              Text(
                'Voltage & System Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _voltageController,
                decoration: InputDecoration(
                  labelText: 'Voltage Class *',
                  hintText: 'e.g., Volt-01',
                  prefixIcon: const Icon(Icons.numbers),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),

              // ✅ VOLTAGE_CLASS Dropdown
              // if (_isLoadingDropdowns)
              //   const Center(
              //     child: SizedBox(
              //       height: 20,
              //       width: 20,
              //       child: CircularProgressIndicator(strokeWidth: 2),
              //     ),
              //   )
              // else
              //   DropdownButtonFormField<String?>(
              //     value: _voltageClass,
              //     decoration: InputDecoration(
              //       labelText: 'Voltage Class *',
              //       hintText: 'Select voltage class',
              //       prefixIcon: const Icon(Icons.flash_on),
              //       border: OutlineInputBorder(
              //           borderRadius: BorderRadius.circular(8)),
              //     ),
              //     items: _dropdownItems['VOLTAGE_CLASS'] ?? [],
              //     onChanged: (value) {
              //       if (value != null) {
              //         final displayValue =
              //         _getDisplayValue('VOLTAGE_CLASS', value);
              //         setState(() {
              //           _voltageClass = value;
              //           _dropdownDisplayValues['VOLTAGE_CLASS'] = displayValue;
              //         });
              //         print(
              //             '✅ VOLTAGE_CLASS: VID=$value → Display=$displayValue');
              //       }
              //     },
              //   ),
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
              const SizedBox(height: 20),

              // CT Ratios Section
              Text(
                'CT Ratios Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _availableCTRatiosController,
                decoration: InputDecoration(
                  labelText: 'Available CT Ratios',
                  hintText: 'e.g., 100/5, 200/5, 400/5',
                  prefixIcon: const Icon(Icons.list),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _connectedCTRatiosController,
                decoration: InputDecoration(
                  labelText: 'Connected CT Ratios',
                  hintText: 'e.g., 200/5',
                  prefixIcon: const Icon(Icons.link),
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
                controller: _rtdStimeVthstndCurrentDurController,
                decoration: InputDecoration(
                  labelText: 'RTD Short Time Withstand Current Duration',
                  hintText: 'e.g., 30s',
                  prefixIcon: const Icon(Icons.timer),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _rtdStimeVthstndCurrentController,
                decoration: InputDecoration(
                  labelText: 'RTD Short Time Withstand Current (A)',
                  hintText: 'e.g., 5000',
                  prefixIcon: const Icon(Icons.flash_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Type & Configuration Section
              Text(
                'Type & Configuration',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // ✅ IS_CT_OR_NCT Dropdown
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
                  value: _isCtOrNct,
                  decoration: InputDecoration(
                    labelText: 'CT/NCT Type *',
                    hintText: 'Select type',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['IS_CT_OR_NCT'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('IS_CT_OR_NCT', value);
                      setState(() {
                        _isCtOrNct = value;
                        _dropdownDisplayValues['IS_CT_OR_NCT'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ IS_CT_OR_NCT: VID=$value → Display=$displayValue');
                      }
                    }
                  },
                  validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
                ),
              const SizedBox(height: 12),

              // ✅ NO_OF_CORES Dropdown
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
                  value: _noOfCores,
                  decoration: InputDecoration(
                    labelText: 'No. of Cores',
                    hintText: 'Select number of cores',
                    prefixIcon: const Icon(Icons.grain),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropdownItems['NO_OF_CORES'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('NO_OF_CORES', value);
                      setState(() {
                        _noOfCores = value;
                        _dropdownDisplayValues['NO_OF_CORES'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ NO_OF_CORES: VID=$value → Display=$displayValue');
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

              // ✅ IN_OUT_SERVICE Dropdown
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
                  items: _dropdownItems['IN_OUT_SERVICE'] ?? [],
                  onChanged: (value) {
                    if (value != null) {
                      final displayValue =
                      _getDisplayValue('IN_OUT_SERVICE', value);
                      setState(() {
                        _inOutService = value;
                        _dropdownDisplayValues['IN_OUT_SERVICE'] = displayValue;
                      });
                      if (kDebugMode) {
                        print(
                            '✅ IN_OUT_SERVICE: VID=$value → Display=$displayValue');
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
                'CT Photos',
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
                      '📸 ${_ctPhotos.length} photo(s) attached',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (_ctPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _ctPhotos.length,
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
                              _ctPhotos[index],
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
    _substationCodeController.dispose();
    _bayIdController.dispose();
    _voltageController.dispose();
    _bayNameController.dispose();
    _currentTransformerIdController.dispose();
    _highestSystemVoltageController.dispose();
    _availableCTRatiosController.dispose();
    _connectedCTRatiosController.dispose();
    _rtdStimeVthstndCurrentDurController.dispose();
    _rtdStimeVthstndCurrentController.dispose();
    _divisionCodeController.dispose();
    _sourceIdController.dispose();
    super.dispose();
  }
}