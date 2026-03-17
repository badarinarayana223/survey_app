import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/marker_data.dart';
import '../services/database_service.dart';
import 'package:path/path.dart' as path;
import '../services/picklist_service.dart';

class TransmissionLineData {
  final int sequence;
  String? lineName;
  String? lineCode;
  String? voltageClass;
  String? insulatorType;
  String? noOfString;
  String? noOfInsulatorPerString;
  String? insulatorMake;
  String? insulatorStrength;
  String? typeOfConductor;
  String? conductorMaterial;
  String? realShareOfTower;
  String? bundlingType;
  String? bundlingTypeOthers;
  String? spanLineType;
  String? doc;
  String? tlmSection;
  String? tlmSubdivision;
  String? length;
  String? lengthUnit;
  String? phase;
  String? posR;
  String? posX;
  String? posY;
  String? zeroX;
  String? zeroR;
  String? zeroY;
  String? ownership;
  String? inOutService;
  String? departmentCode;
  String? division;
  String? divisionCode;

  TransmissionLineData({
    required this.sequence,
    this.lineName,
    this.lineCode,
    this.voltageClass,
    this.insulatorType,
    this.noOfString,
    this.noOfInsulatorPerString,
    this.insulatorMake,
    this.insulatorStrength,
    this.typeOfConductor,
    this.conductorMaterial,
    this.realShareOfTower,
    this.bundlingType,
    this.bundlingTypeOthers,
    this.spanLineType,
    this.doc,
    this.tlmSection,
    this.tlmSubdivision,
    this.length,
    this.lengthUnit,
    this.phase,
    this.posR,
    this.posX,
    this.posY,
    this.zeroX,
    this.zeroR,
    this.zeroY,
    this.ownership,
    this.inOutService,
    this.departmentCode,
    this.division,
    this.divisionCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'SEQUENCE': sequence,
      'LINE_NAME': lineName ?? '',
      'LINE_CODE': lineCode ?? '',
      'VOLTAGE_CLASS': voltageClass ?? '',
      'INSULATOR_TYPE': insulatorType ?? '',
      'NO_OF_STRING': noOfString ?? '',
      'NO_OF_INSULATOR_PER_STRING': noOfInsulatorPerString ?? '',
      'INSULATOR_MAKE': insulatorMake ?? '',
      'INSULATOR_STRENGTH': insulatorStrength ?? '',
      'TYPE_OF_CONDUCTOR': typeOfConductor ?? '',
      'CONDUCTOR_MATERIAL': conductorMaterial ?? '',
      'REAL_SHAREDTOWER': realShareOfTower ?? '',
      'BUNDLING_TYPE': bundlingType ?? '',
      'BUNDLING_TYPE_OTHERS': bundlingTypeOthers ?? '',
      'SPAN_LINE_TYPE': spanLineType ?? '',
      'DOC': doc ?? '',
      'TLM_SECTION': tlmSection ?? '',
      'TLM_SUBDIVISION': tlmSubdivision ?? '',
      'LENGTH': length ?? '',
      'LENGTH_UNIT': lengthUnit ?? '',
      'PHASE': phase ?? '',
      'POS_R': posR ?? '',
      'POS_X': posX ?? '',
      'POS_Y': posY ?? '',
      'ZERO_X': zeroX ?? '',
      'ZERO_R': zeroR ?? '',
      'ZERO_Y': zeroY ?? '',
      'OWNERSHIP': ownership ?? '',
      'INOUTSERVICE': inOutService ?? '',
      'DEPARTMENTCODE': departmentCode ?? '',
      'DIVISION': division ?? '',
      'DIVISION_CODE': divisionCode ?? '',
    };
  }

  factory TransmissionLineData.fromMap(Map<String, dynamic> map) {
    return TransmissionLineData(
      sequence: map['SEQUENCE'] ?? 0,
      lineName: map['LINE_NAME'],
      lineCode: map['LINE_CODE'],
      voltageClass: map['VOLTAGE_CLASS'],
      insulatorType: map['INSULATOR_TYPE'],
      noOfString: map['NO_OF_STRING'],
      noOfInsulatorPerString: map['NO_OF_INSULATOR_PER_STRING'],
      insulatorMake: map['INSULATOR_MAKE'],
      insulatorStrength: map['INSULATOR_STRENGTH'],
      typeOfConductor: map['TYPE_OF_CONDUCTOR'],
      conductorMaterial: map['CONDUCTOR_MATERIAL'],
      realShareOfTower: map['REAL_SHAREDTOWER'],
      bundlingType: map['BUNDLING_TYPE'],
      bundlingTypeOthers: map['BUNDLING_TYPE_OTHERS'],
      spanLineType: map['SPAN_LINE_TYPE'],
      doc: map['DOC'],
      tlmSection: map['TLM_SECTION'],
      tlmSubdivision: map['TLM_SUBDIVISION'],
      length: map['LENGTH'],
      lengthUnit: map['LENGTH_UNIT'],
      phase: map['PHASE'],
      posR: map['POS_R'],
      posX: map['POS_X'],
      posY: map['POS_Y'],
      zeroX: map['ZERO_X'],
      zeroR: map['ZERO_R'],
      zeroY: map['ZERO_Y'],
      ownership: map['OWNERSHIP'],
      inOutService: map['INOUTSERVICE'],
      departmentCode: map['DEPARTMENTCODE'],
      division: map['DIVISION'],
      divisionCode: map['DIVISION_CODE'],
    );
  }

  List<String> validate() {
    final errors = <String>[];
    if ((lineName ?? '').isEmpty) errors.add('Line Name is required *');
    if ((lineCode ?? '').isEmpty) errors.add('Line Code is required *');
    if ((voltageClass ?? '').isEmpty) errors.add('Voltage Class is required *');
    if ((insulatorType ?? '').isEmpty) {
      errors.add('Insulator Type is required *');
    }
    if ((noOfString ?? '').isEmpty) errors.add('No of Strings is required *');
    if ((noOfInsulatorPerString ?? '').isEmpty) {
      errors.add('No of Insulators per String is required *');
    }
    if ((insulatorMake ?? '').isEmpty) {
      errors.add('Insulator Make is required *');
    }
    if ((insulatorStrength ?? '').isEmpty) {
      errors.add('Insulator Strength is required *');
    }
    if ((typeOfConductor ?? '').isEmpty) {
      errors.add('Type of Conductor is required *');
    }
    if ((conductorMaterial ?? '').isEmpty) {
      errors.add('Conductor Material is required *');
    }
    if ((realShareOfTower ?? '').isEmpty) {
      errors.add('Real Share of Tower is required *');
    }
    if ((bundlingType ?? '').isEmpty) errors.add('Bundling Type is required *');
    if ((spanLineType ?? '').isEmpty) {
      errors.add('Span Line Type is required *');
    }
    if ((length ?? '').isEmpty) errors.add('Length is required *');
    if ((lengthUnit ?? '').isEmpty) errors.add('Length Unit is required *');
    if ((phase ?? '').isEmpty) errors.add('Phase is required *');
    if ((posR ?? '').isEmpty) errors.add('POS_R is required *');
    if ((posX ?? '').isEmpty) errors.add('POS_X is required *');
    if ((posY ?? '').isEmpty) errors.add('POS_Y is required *');
    if ((zeroX ?? '').isEmpty) errors.add('ZERO_X is required *');
    if ((zeroR ?? '').isEmpty) errors.add('ZERO_R is required *');
    if ((zeroY ?? '').isEmpty) errors.add('ZERO_Y is required *');
    if ((ownership ?? '').isEmpty) errors.add('Ownership is required *');
    if ((inOutService ?? '').isEmpty) {
      errors.add('In/Out Service is required *');
    }
    return errors;
  }

  bool isComplete() => validate().isEmpty;
}

// ==================== TRANSMISSION LINE FORM WIDGET ====================
class TransmissionLineForm extends StatefulWidget {
  final TransmissionLineData transmissionLine;
  final int circuitNumber;
  final String? departmentCode;
  final String? division;
  final String? divisionCode;

  const TransmissionLineForm({
    Key? key,
    required this.transmissionLine,
    required this.circuitNumber,
    this.departmentCode,
    this.division,
    this.divisionCode,
  }) : super(key: key);

  @override
  State<TransmissionLineForm> createState() => _TransmissionLineFormState();
}

class _TransmissionLineFormState extends State<TransmissionLineForm> {
  // ✅ TEXT FIELD CONTROLLERS
  late TextEditingController _lineNameController;
  late TextEditingController _lineCodeController;
  late TextEditingController _noOfStringController;
  late TextEditingController _noOfInsulatorPerStringController;
  late TextEditingController _insulatorMakeController;
  late TextEditingController _bundlingTypeOthersController;
  late TextEditingController _docController;
  late TextEditingController _tlmSectionController;
  late TextEditingController _tlmSubdivisionController;
  late TextEditingController _lengthController;
  late TextEditingController _lengthUnitController;
  late TextEditingController _phaseController;
  late TextEditingController _posRController;
  late TextEditingController _posXController;
  late TextEditingController _posYController;
  late TextEditingController _zeroXController;
  late TextEditingController _zeroRController;
  late TextEditingController _zeroYController;

  // ✅ DROPDOWN STATE (10 DROPDOWNS ONLY)
  late String? _selectedVoltageClass;
  late String? _selectedInsulatorType;
  late String? _selectedInsulatorStrength;
  late String? _selectedTypeOfConductor;
  late String? _selectedConductorMaterial;
  late String? _selectedRealShareOfTower;
  late String? _selectedBundlingType;
  late String? _selectedSpanLineType;
  late String? _selectedOwnership;
  late String? _selectedInOutService;

  // ✅ PICKLIST ITEMS
  late Map<String, List<DropdownMenuItem<String?>>> _dropdownItems = {};
  bool _isLoadingDropdowns = false;

  // ✅ NEW: VID-TO-DISPLAY-VALUE MAPS
  late Map<String, Map<String, String>> _vidToValueMaps = {};

  late final Map<String, String> _dropdownDisplayValues = {
    'VOLTAGE_CLASS': '',
    'INSULATOR_TYPE': '',
    'INSULATOR_STRENGTH': '',
    'TYPE_OF_CONDUCTOR': '',
    'CONDUCTOR_MATERIAL': '',
    'REAL_SHAREDTOWER': '',
    'BUNDLING_TYPE': '',
    'SPAN_LINE_TYPE': '',
    'OWNERSHIP': '',
    'INOUTSERVICE': '',
  };

  final PickListService _picklistService = PickListService();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadPickListOptions();
  }

  void _initializeControllers() {
    _lineNameController =
        TextEditingController(text: widget.transmissionLine.lineName ?? '');
    _lineCodeController =
        TextEditingController(text: widget.transmissionLine.lineCode ?? '');
    _noOfStringController =
        TextEditingController(text: widget.transmissionLine.noOfString ?? '');
    _noOfInsulatorPerStringController = TextEditingController(
        text: widget.transmissionLine.noOfInsulatorPerString ?? '');
    _insulatorMakeController = TextEditingController(
        text: widget.transmissionLine.insulatorMake ?? '');
    _bundlingTypeOthersController = TextEditingController(
        text: widget.transmissionLine.bundlingTypeOthers ?? '');
    _docController =
        TextEditingController(text: widget.transmissionLine.doc ?? '');
    _tlmSectionController =
        TextEditingController(text: widget.transmissionLine.tlmSection ?? '');
    _tlmSubdivisionController = TextEditingController(
        text: widget.transmissionLine.tlmSubdivision ?? '');
    _lengthController =
        TextEditingController(text: widget.transmissionLine.length ?? '');
    _lengthUnitController =
        TextEditingController(text: widget.transmissionLine.lengthUnit ?? '');
    _phaseController =
        TextEditingController(text: widget.transmissionLine.phase ?? '');
    _posRController =
        TextEditingController(text: widget.transmissionLine.posR ?? '');
    _posXController =
        TextEditingController(text: widget.transmissionLine.posX ?? '');
    _posYController =
        TextEditingController(text: widget.transmissionLine.posY ?? '');
    _zeroXController =
        TextEditingController(text: widget.transmissionLine.zeroX ?? '');
    _zeroRController =
        TextEditingController(text: widget.transmissionLine.zeroR ?? '');
    _zeroYController =
        TextEditingController(text: widget.transmissionLine.zeroY ?? '');

    // ✅ CHANGED: Initialize dropdown values to null (NOT display text)
    _selectedVoltageClass = null;
    _selectedInsulatorType = null;
    _selectedInsulatorStrength = null;
    _selectedTypeOfConductor = null;
    _selectedConductorMaterial = null;
    _selectedRealShareOfTower = null;
    _selectedBundlingType = null;
    _selectedSpanLineType = null;
    _selectedOwnership = null;
    _selectedInOutService = null;
  }

// 2️⃣ ADD THIS NEW METHOD (anywhere after _initializeControllers):
  /// ✅ NEW: Convert display text to VID
  String? _getVidFromDisplayValue(String fieldName, String? displayValue) {
    if (displayValue == null || displayValue.isEmpty) {
      return null;
    }

    final vidMap = _vidToValueMaps[fieldName] ?? {};

    if (kDebugMode) {
      print('🔍 Looking up: $fieldName = "$displayValue"');
    }
    if (kDebugMode) {
      print('   Available VIDs: ${vidMap.keys.toList()}');
    }

    // Find the VID that matches this display value
    for (var entry in vidMap.entries) {
      if (entry.value == displayValue) {
        if (kDebugMode) {
          print('   ✅ Found: VID = ${entry.key}');
        }
        return entry.key; // Return the VID
      }
    }

    if (kDebugMode) {
      print('   ❌ Not found');
    }
    return null;
  }

  /// ✅ LOAD PICKLIST DROPDOWNS (10 FIELDS ONLY)
  Future<void> _loadPickListOptions() async {
    try {
      setState(() => _isLoadingDropdowns = true);
      if (kDebugMode) {
        print(
            '📦 [Circuit ${widget.circuitNumber}] Loading TRANSMISSION_LINE picklists...');
      }

      // ✅ 10 DROPDOWN FIELDS ONLY (Phase and Length Unit are TEXT)
      final fields = {
        'VOLTAGE_CLASS': 'VOLTAGE_CLASS',
        'INSULATOR_TYPE': 'INSULATOR_TYPE',
        'INSULATOR_STRENGTH': 'INSULATOR_STRENGTH',
        'TYPE_OF_CONDUCTOR': 'TYPE_OF_CONDUCTOR',
        'CONDUCTOR_MATERIAL': 'CONDUCTOR_MATERIAL',
        'REAL_SHAREDTOWER': 'REAL_SHAREDTOWER',
        'BUNDLING_TYPE': 'BUNDLING_TYPE',
        'SPAN_LINE_TYPE': 'SPAN_LINE_TYPE',
        'OWNERSHIP': 'OWNERSHIP',
        'INOUTSERVICE': 'INOUTSERVICE',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems =
              await _picklistService.getDropdownMenuItems('TLINE', field);
          items[field] = fieldItems;

          // ✅ NEW: Get VID to display value map
          final vidMap =
              await _picklistService.getVidToValueMap('TLINE', field);
          vidMaps[field] = vidMap;

          if (kDebugMode) {
            print('   ✅ $field: ${fieldItems.length} options');
          }
        } catch (e) {
          if (kDebugMode) {
            print('   ⚠️ Error loading $field: $e');
          }
          items[field] = [];
          vidMaps[field] = {}; // ✅ NEW: Empty map if error
        }
      }

      if (mounted) {
        setState(() {
          _dropdownItems = items;
          _vidToValueMaps = vidMaps; // ✅ NEW: Store VID maps
          _isLoadingDropdowns = false;
          _restoreSavedDropdownValues(); // ✅ NEW: Restore saved values
        });
      }

      if (kDebugMode) {
        print('✅ Circuit ${widget.circuitNumber} - All 10 picklists loaded');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error loading picklists: $e');
      }
      if (mounted) {
        setState(() => _isLoadingDropdowns = false);
      }
    }
  }

  /// ✅ NEW: Convert VID to Display Text
  String _getDisplayValue(String fieldName, String? vid) {
    if (vid == null || vid.isEmpty) {
      return '';
    }

    final vidMap = _vidToValueMaps[fieldName] ?? {};
    return vidMap[vid] ?? vid; // Return display value or VID if not found
  }

  /// ✅ NEW: Restore saved display values
  void _restoreSavedDropdownValues() {
    try {
      if (kDebugMode) {
        print(
            '🔄 [Circuit ${widget.circuitNumber}] Restoring saved dropdown values...');
      }

      // Get saved DISPLAY values from transmission line data
      final savedVoltageClass = widget.transmissionLine.voltageClass;
      final savedInsulatorType = widget.transmissionLine.insulatorType;
      final savedInsulatorStrength = widget.transmissionLine.insulatorStrength;
      final savedTypeOfConductor = widget.transmissionLine.typeOfConductor;
      final savedConductorMaterial = widget.transmissionLine.conductorMaterial;
      final savedRealShareOfTower = widget.transmissionLine.realShareOfTower;
      final savedBundlingType = widget.transmissionLine.bundlingType;
      final savedSpanLineType = widget.transmissionLine.spanLineType;
      final savedOwnership = widget.transmissionLine.ownership;
      final savedInOutService = widget.transmissionLine.inOutService;

      if (kDebugMode) {
        print('   📥 Saved display values:');
      }
      if (kDebugMode) {
        print('   VoltageClass: "$savedVoltageClass"');
      }
      if (kDebugMode) {
        print('   InsulatorType: "$savedInsulatorType"');
      }

      // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching
      if (kDebugMode) {
        print('   🔄 Converting display text to VIDs:');
      }
      _selectedVoltageClass =
          _getVidFromDisplayValue('VOLTAGE_CLASS', savedVoltageClass);
      _selectedInsulatorType =
          _getVidFromDisplayValue('INSULATOR_TYPE', savedInsulatorType);
      _selectedInsulatorStrength =
          _getVidFromDisplayValue('INSULATOR_STRENGTH', savedInsulatorStrength);
      _selectedTypeOfConductor =
          _getVidFromDisplayValue('TYPE_OF_CONDUCTOR', savedTypeOfConductor);
      _selectedConductorMaterial =
          _getVidFromDisplayValue('CONDUCTOR_MATERIAL', savedConductorMaterial);
      _selectedRealShareOfTower =
          _getVidFromDisplayValue('REAL_SHAREDTOWER', savedRealShareOfTower);
      _selectedBundlingType =
          _getVidFromDisplayValue('BUNDLING_TYPE', savedBundlingType);
      _selectedSpanLineType =
          _getVidFromDisplayValue('SPAN_LINE_TYPE', savedSpanLineType);
      _selectedOwnership = _getVidFromDisplayValue('OWNERSHIP', savedOwnership);
      _selectedInOutService =
          _getVidFromDisplayValue('INOUTSERVICE', savedInOutService);

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('   ✅ Restored VIDs:');
      }
      if (kDebugMode) {
        print('   _selectedVoltageClass = $_selectedVoltageClass');
      }
      if (kDebugMode) {
        print('   _selectedInsulatorType = $_selectedInsulatorType');
      }

      // Store display values for reference
      _dropdownDisplayValues['VOLTAGE_CLASS'] = savedVoltageClass ?? '';
      _dropdownDisplayValues['INSULATOR_TYPE'] = savedInsulatorType ?? '';
      _dropdownDisplayValues['INSULATOR_STRENGTH'] =
          savedInsulatorStrength ?? '';
      _dropdownDisplayValues['TYPE_OF_CONDUCTOR'] = savedTypeOfConductor ?? '';
      _dropdownDisplayValues['CONDUCTOR_MATERIAL'] =
          savedConductorMaterial ?? '';
      _dropdownDisplayValues['REAL_SHAREDTOWER'] = savedRealShareOfTower ?? '';
      _dropdownDisplayValues['BUNDLING_TYPE'] = savedBundlingType ?? '';
      _dropdownDisplayValues['SPAN_LINE_TYPE'] = savedSpanLineType ?? '';
      _dropdownDisplayValues['OWNERSHIP'] = savedOwnership ?? '';
      _dropdownDisplayValues['INOUTSERVICE'] = savedInOutService ?? '';

      if (kDebugMode) {
        print('   📝 Display values for reference:');
      }
      _dropdownDisplayValues.forEach((key, value) {
        if (kDebugMode) {
          print('   $key: "$value"');
        }
      });

      if (kDebugMode) {
        print('   ✅ Restoration complete');
      }
    } catch (e) {
      if (kDebugMode) {
        print('   ⚠️ Error restoring values: $e');
      }
    }
  }

  void _updateTransmissionLineData() {
    widget.transmissionLine.lineName = _lineNameController.text;
    widget.transmissionLine.lineCode = _lineCodeController.text;

    // ✅ STORE DISPLAY TEXT, NOT VID
    widget.transmissionLine.voltageClass =
        _dropdownDisplayValues['VOLTAGE_CLASS'] ?? _selectedVoltageClass;
    widget.transmissionLine.insulatorType =
        _dropdownDisplayValues['INSULATOR_TYPE'] ?? _selectedInsulatorType;
    widget.transmissionLine.insulatorStrength =
        _dropdownDisplayValues['INSULATOR_STRENGTH'] ??
            _selectedInsulatorStrength;
    widget.transmissionLine.typeOfConductor =
        _dropdownDisplayValues['TYPE_OF_CONDUCTOR'] ?? _selectedTypeOfConductor;
    widget.transmissionLine.conductorMaterial =
        _dropdownDisplayValues['CONDUCTOR_MATERIAL'] ??
            _selectedConductorMaterial;
    widget.transmissionLine.realShareOfTower =
        _dropdownDisplayValues['REAL_SHAREDTOWER'] ?? _selectedRealShareOfTower;
    widget.transmissionLine.bundlingType =
        _dropdownDisplayValues['BUNDLING_TYPE'] ?? _selectedBundlingType;
    widget.transmissionLine.spanLineType =
        _dropdownDisplayValues['SPAN_LINE_TYPE'] ?? _selectedSpanLineType;
    widget.transmissionLine.ownership =
        _dropdownDisplayValues['OWNERSHIP'] ?? _selectedOwnership;
    widget.transmissionLine.inOutService =
        _dropdownDisplayValues['INOUTSERVICE'] ?? _selectedInOutService;

    // Text fields
    widget.transmissionLine.noOfString = _noOfStringController.text;
    widget.transmissionLine.noOfInsulatorPerString =
        _noOfInsulatorPerStringController.text;
    widget.transmissionLine.insulatorMake = _insulatorMakeController.text;
    widget.transmissionLine.bundlingTypeOthers =
        _bundlingTypeOthersController.text;
    widget.transmissionLine.doc = _docController.text;
    widget.transmissionLine.tlmSection = _tlmSectionController.text;
    widget.transmissionLine.tlmSubdivision = _tlmSubdivisionController.text;
    widget.transmissionLine.length = _lengthController.text;
    widget.transmissionLine.lengthUnit = _lengthUnitController.text;
    widget.transmissionLine.phase = _phaseController.text;
    widget.transmissionLine.posR = _posRController.text;
    widget.transmissionLine.posX = _posXController.text;
    widget.transmissionLine.posY = _posYController.text;
    widget.transmissionLine.zeroX = _zeroXController.text;
    widget.transmissionLine.zeroR = _zeroRController.text;
    widget.transmissionLine.zeroY = _zeroYController.text;
    widget.transmissionLine.departmentCode = widget.departmentCode;
    widget.transmissionLine.division = widget.division;
    widget.transmissionLine.divisionCode = widget.divisionCode;
  }

  // ✅ Helper to build dropdown
  Widget _buildDropdown({
    required String label,
    required String? value,
    required Function(String?) onChanged,
    required String fieldKey,
  }) {
    if (_isLoadingDropdowns) {
      return const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2));
    }
    return DropdownButtonFormField<String?>(
      value: value,
      decoration: InputDecoration(
        labelText: '$label *',
        prefixIcon: const Icon(Icons.category, size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        isDense: true,
      ),
      // ✅ NEW: Style for selected value (black & bold)
      style: const TextStyle(
        color: Color.fromARGB(255, 133, 129, 129),
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
      items: _dropdownItems[fieldKey] ?? [],
      onChanged: (newValue) {
        if (newValue != null) {
          // ✅ Convert VID to display text
          final displayValue = _getDisplayValue(fieldKey, newValue);

          setState(() {
            onChanged(newValue);
            // ✅ Store display value
            _dropdownDisplayValues[fieldKey] = displayValue;
            _updateTransmissionLineData();
          });

          if (kDebugMode) {
            print('✅ [$label] VID=$newValue → Display=$displayValue');
          }
        }
      },
      validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = widget.transmissionLine.isComplete();

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isComplete ? Colors.green[50] : Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: isComplete ? Colors.green : Colors.blue, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circuit Header with Status
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isComplete ? Colors.green : Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Circuit ${widget.circuitNumber}',
                  style: const TextStyle(
                      color: Color.fromARGB(255, 12, 1, 1),
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ),
              const Spacer(),
              Chip(
                label: Text(isComplete ? '✅ Complete' : '⚠️ Incomplete'),
                backgroundColor: isComplete ? Colors.green : Colors.orange,
                labelStyle: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // LINE INFORMATION
          Text('Line Information (All Required *)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700])),
          const SizedBox(height: 8),
          TextField(
            controller: _lineNameController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'Line Name *',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'e.g., North Line',
              prefixIcon: const Icon(Icons.label, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText: (_lineNameController.text.isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _lineCodeController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'Line Code *',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'e.g., L-001',
              prefixIcon: const Icon(Icons.code, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText: (_lineCodeController.text.isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 10),
          _buildDropdown(
            label: 'Voltage Class',
            value: _selectedVoltageClass,
            onChanged: (val) => _selectedVoltageClass = val,
            fieldKey: 'VOLTAGE_CLASS',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phaseController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'Phase *',
              hintText: 'e.g., R, Y, B, RY, YB, RB, RYB',
              prefixIcon: const Icon(Icons.electric_bolt, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText: (_phaseController.text.isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 16),

          // INSULATOR DETAILS
          Text('Insulator Details (All Required *)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700])),
          const SizedBox(height: 8),
          _buildDropdown(
            label: 'Insulator Type',
            value: _selectedInsulatorType,
            onChanged: (val) => _selectedInsulatorType = val,
            fieldKey: 'INSULATOR_TYPE',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noOfStringController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'No of Strings *',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'e.g., 2',
              prefixIcon: const Icon(Icons.numbers, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText:
                  (_noOfStringController.text.isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noOfInsulatorPerStringController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'No of Insulators per String *',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'e.g., 12',
              prefixIcon: const Icon(Icons.numbers, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText: (_noOfInsulatorPerStringController.text.isEmpty)
                  ? 'Required'
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _insulatorMakeController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'Insulator Make *',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'e.g., ABB, Supplier',
              prefixIcon: const Icon(Icons.business, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText:
                  (_insulatorMakeController.text.isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 10),
          _buildDropdown(
            label: 'Insulator Strength',
            value: _selectedInsulatorStrength,
            onChanged: (val) => _selectedInsulatorStrength = val,
            fieldKey: 'INSULATOR_STRENGTH',
          ),
          const SizedBox(height: 16),

          // CONDUCTOR DETAILS
          Text('Conductor Details (All Required *)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700])),
          const SizedBox(height: 8),
          _buildDropdown(
            label: 'Type of Conductor',
            value: _selectedTypeOfConductor,
            onChanged: (val) => _selectedTypeOfConductor = val,
            fieldKey: 'TYPE_OF_CONDUCTOR',
          ),
          const SizedBox(height: 10),
          _buildDropdown(
            label: 'Conductor Material',
            value: _selectedConductorMaterial,
            onChanged: (val) => _selectedConductorMaterial = val,
            fieldKey: 'CONDUCTOR_MATERIAL',
          ),
          const SizedBox(height: 16),

          // BUNDLING & CONFIGURATION
          Text('Bundling & Configuration (All Required *)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700])),
          const SizedBox(height: 8),
          _buildDropdown(
            label: 'Bundling Type',
            value: _selectedBundlingType,
            onChanged: (val) => _selectedBundlingType = val,
            fieldKey: 'BUNDLING_TYPE',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bundlingTypeOthersController,
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              labelText: 'Bundling Type Others',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'Additional details (Optional)',
              prefixIcon: const Icon(Icons.notes, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          _buildDropdown(
            label: 'Span Line Type',
            value: _selectedSpanLineType,
            onChanged: (val) => _selectedSpanLineType = val,
            fieldKey: 'SPAN_LINE_TYPE',
          ),
          const SizedBox(height: 16),

          // TOWER & MEASUREMENT
          Text('Tower & Measurement (All Required *)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700])),
          const SizedBox(height: 8),
          _buildDropdown(
            label: 'Real Share of Tower',
            value: _selectedRealShareOfTower,
            onChanged: (val) => _selectedRealShareOfTower = val,
            fieldKey: 'REAL_SHAREDTOWER',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _lengthController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              labelText: 'Length *',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'e.g., 100',
              prefixIcon: const Icon(Icons.straighten, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText: (_lengthController.text.isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _lengthUnitController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'Length Unit *',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'e.g., m, km, ft, miles',
              prefixIcon: const Icon(Icons.category, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              errorText:
                  (_lengthUnitController.text.isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 16),

          // POSITION DATA
          const Text('Position Data - Power System (All Required *)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _posRController,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) =>
                      setState(() => _updateTransmissionLineData()),
                  decoration: InputDecoration(
                    labelText: 'POS_R *',
                    labelStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    hintText: 'Real',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                    errorText:
                        (_posRController.text.isEmpty) ? 'Required' : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _posXController,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) =>
                      setState(() => _updateTransmissionLineData()),
                  decoration: InputDecoration(
                    labelText: 'POS_X *',
                    labelStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    hintText: 'Reactance',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                    errorText:
                        (_posXController.text.isEmpty) ? 'Required' : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _posYController,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) =>
                      setState(() => _updateTransmissionLineData()),
                  decoration: InputDecoration(
                    labelText: 'POS_Y *',
                    labelStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                    errorText:
                        (_posYController.text.isEmpty) ? 'Required' : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _zeroXController,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) =>
                      setState(() => _updateTransmissionLineData()),
                  decoration: InputDecoration(
                    labelText: 'ZERO_X *',
                    labelStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    hintText: 'Zero Real',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                    errorText:
                        (_zeroXController.text.isEmpty) ? 'Required' : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _zeroRController,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) =>
                      setState(() => _updateTransmissionLineData()),
                  decoration: InputDecoration(
                    labelText: 'ZERO_R *',
                    labelStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    hintText: 'Zero Reactance',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                    errorText:
                        (_zeroRController.text.isEmpty) ? 'Required' : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _zeroYController,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) =>
                      setState(() => _updateTransmissionLineData()),
                  decoration: InputDecoration(
                    labelText: 'ZERO_Y *',
                    labelStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                    errorText:
                        (_zeroYController.text.isEmpty) ? 'Required' : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ADDITIONAL INFORMATION
          Text('Additional Information',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700])),
          const SizedBox(height: 8),
          TextField(
            controller: _docController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'DOC',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'Details/Document (Optional)',
              prefixIcon: const Icon(Icons.description, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _tlmSectionController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'TLM Section',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'Section identifier (Optional)',
              prefixIcon: const Icon(Icons.category, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _tlmSubdivisionController,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 14,
            ),
            onChanged: (_) => setState(() => _updateTransmissionLineData()),
            decoration: InputDecoration(
              labelText: 'TLM Subdivision',
              labelStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'Subdivision identifier (Optional)',
              prefixIcon: const Icon(Icons.category, size: 18),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          _buildDropdown(
            label: 'Ownership',
            value: _selectedOwnership,
            onChanged: (val) => _selectedOwnership = val,
            fieldKey: 'OWNERSHIP',
          ),
          const SizedBox(height: 10),
          _buildDropdown(
            label: 'In/Out Service',
            value: _selectedInOutService,
            onChanged: (val) => _selectedInOutService = val,
            fieldKey: 'INOUTSERVICE',
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _lineNameController.dispose();
    _lineCodeController.dispose();
    _noOfStringController.dispose();
    _noOfInsulatorPerStringController.dispose();
    _insulatorMakeController.dispose();
    _bundlingTypeOthersController.dispose();
    _docController.dispose();
    _tlmSectionController.dispose();
    _tlmSubdivisionController.dispose();
    _lengthController.dispose();
    _lengthUnitController.dispose();
    _phaseController.dispose();
    _posRController.dispose();
    _posXController.dispose();
    _posYController.dispose();
    _zeroXController.dispose();
    _zeroRController.dispose();
    _zeroYController.dispose();
    super.dispose();
  }
}

// ==================== MAIN TOWER ATTRIBUTES DIALOG (UPDATED) ====================
class TowerAttributesDialog extends StatefulWidget {
  final MarkerData markerData;
  final VoidCallback onMarkerUpdated;
  final VoidCallback onRemove;

  const TowerAttributesDialog({
    Key? key,
    required this.markerData,
    required this.onMarkerUpdated,
    required this.onRemove,
  }) : super(key: key);

  @override
  State<TowerAttributesDialog> createState() => _TowerAttributesDialogState();
}

class _TowerAttributesDialogState extends State<TowerAttributesDialog> {
  // Controllers for all text fields
  late TextEditingController _departmentCodeController;
  late TextEditingController _divisionController;
  late TextEditingController _towerNoController;
  late TextEditingController _crossingNameController;
  late TextEditingController _assetCodeController;
  late TextEditingController _divisionCodeController;
  late TextEditingController _noOfCircuitsController;
  late TextEditingController _startTowerDeptCodeController;

  // Existing Checkbox states
  late bool _numberPlateAvailable;
  late bool _phasePlateAvailable;
  late bool _circuitePlateAvailable;
  late bool _lineCrossAvailable;
  late bool _crossingLineStrengthened;

  // NEW Checkbox states
  late bool _groundWireAvailable;
  late bool _antiClimbingDeviceAvailable;
  late bool _dangerBoardAvailable;
  late bool _spaceAvailable;
  late bool _vibrationDamperAvailable;
  late bool _stepBoltsAvailable;
  late bool _adssAvailable;
  late bool _isRetainingWall;

  // Dropdown VID values
  late String? _typeOfTower;
  late String? _typeOfEarthing;
  late String? _typeOfSoil;
  late String? _towerMake;
  late String? _towerExtensionDetails;
  late String? _towerLandType;
  late String? _voltageClass;
  late String? _towerConfig;
  late String? _towerDesign;

  late final Map<String, String> _dropdownDisplayValues = {
    'VOLTAGE_CLASS': '',
    'TOWERCONFIGURATION': '',
    'TOWERDESIGNCODE': '',
    'TYPEOFTOWER': '',
    'TYPEOFEARTHING': '',
    'TYPEOFSOIL': '',
    'TOWER_MAKE': '',
    'TOWEREXTENSIONDETAILS': '',
    'TOWERLANDTYPE': '',
  };

  // ✅ TRANSMISSION LINE DATA
  int _numberOfCircuits = 0;
  late List<TransmissionLineData> _transmissionLines = [];

  // Photo capture
  final ImagePicker _imagePicker = ImagePicker();
  List<File> _towerPhotos = [];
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
    _initializeCheckboxes();
    _loadExistingPhotos();
    _loadPickListOptions();
    _loadExistingTransmissionLines();
  }

  /// ✅ LOAD EXISTING TRANSMISSION LINES
  void _loadExistingTransmissionLines() {
    try {
      final circuitsData =
          widget.markerData.attributes?['TRANSMISSION_LINES'] as List?;
      if (circuitsData != null && circuitsData.isNotEmpty) {
        _transmissionLines = (circuitsData)
            .map((item) =>
                TransmissionLineData.fromMap(item as Map<String, dynamic>))
            .toList();
        _numberOfCircuits = _transmissionLines.length;
        if (kDebugMode) {
          print(
              '✅ Loaded ${_transmissionLines.length} existing transmission lines');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Error loading transmission lines: $e');
      }
    }
  }

  /// ✅ UPDATE NUMBER OF CIRCUITS
  void _updateNumberOfCircuits(int newCount) {
    setState(() {
      if (newCount > _transmissionLines.length) {
        // Add new transmission lines
        for (int i = _transmissionLines.length; i < newCount; i++) {
          _transmissionLines.add(
            TransmissionLineData(
              sequence: i + 1,
              departmentCode: _departmentCodeController.text,
              division: _divisionController.text,
              divisionCode: _divisionCodeController.text,
            ),
          );
        }
      } else if (newCount < _transmissionLines.length) {
        // Remove extra transmission lines
        _transmissionLines.removeRange(newCount, _transmissionLines.length);
      }
      _numberOfCircuits = newCount;
    });

    if (kDebugMode) {
      print('✅ Updated circuits to: $_numberOfCircuits');
    }
  }

  Future<void> _loadPickListOptions() async {
    try {
      setState(() => _isLoadingDropdowns = true);
      if (kDebugMode) {
        print('📦 Loading picklist options from OFFLINE DB (Tower)...');
      }

      final fields = {
        'VOLTAGE_CLASS': 'VOLTAGE_CLASS',
        'TOWERCONFIGURATION': 'TOWERCONFIGURATION',
        'TOWERDESIGNCODE': 'TOWERDESIGNCODE',
        'TYPEOFTOWER': 'TYPEOFTOWER',
        'TYPEOFEARTHING': 'TYPEOFEARTHING',
        'TYPEOFSOIL': 'TYPEOFSOIL',
        'TOWER_MAKE': 'TOWER_MAKE',
        'TOWEREXTENSIONDETAILS': 'TOWEREXTENSIONDETAILS',
        'TOWERLANDTYPE': 'TOWERLANDTYPE',
      };

      final items = <String, List<DropdownMenuItem<String?>>>{};
      final vidMaps = <String, Map<String, String>>{};

      for (final field in fields.keys) {
        try {
          final fieldItems =
              await _picklistService.getDropdownMenuItems('TOWER', field);
          items[field] = fieldItems;

          final vidMap =
              await _picklistService.getVidToValueMap('TOWER', field);
          vidMaps[field] = vidMap;

          if (kDebugMode) {
            print('✅ Loaded $field: ${fieldItems.length} items from offline DB');
          }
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

  String? _getVidFromDisplayValue(String fieldName, String? displayValue) {
    if (displayValue == null || displayValue.isEmpty) {
      return null;
    }

    final vidMap = _vidToValueMaps[fieldName] ?? {};

    if (kDebugMode) {
      print('🔍 Looking up: $fieldName = "$displayValue"');
    }
    if (kDebugMode) {
      print('   Available VIDs: ${vidMap.keys.toList()}');
    }

    // Find the VID that matches this display value
    for (var entry in vidMap.entries) {
      if (entry.value == displayValue) {
        if (kDebugMode) {
          print('   ✅ Found: VID = ${entry.key}');
        }
        return entry.key; // Return the VID
      }
    }

    if (kDebugMode) {
      print('   ❌ Not found');
    }
    return null;
  }

  void _restoreSavedDropdownValues() {
    if (kDebugMode) {
      print('🔄 Restoring saved dropdown values...');
    }
    if (kDebugMode) {
      print('');
    }

    // Get saved DISPLAY values from attributes
    final savedTypeOfTower = widget.markerData.attributes?['TypeOfTower'];
    final savedTypeOfEarthing = widget.markerData.attributes?['TypeOfEarthing'];
    final savedTypeOfSoil = widget.markerData.attributes?['TypeOfSoil'];
    final savedTowerMake = widget.markerData.attributes?['TowerMake'];
    final savedTowerExtension = widget.markerData.attributes?['TowerExtension'];
    final savedTowerLandType = widget.markerData.attributes?['TowerLandType'];
    final savedVoltageClass = widget.markerData.attributes?['VoltageClass'];
    final savedTowerConfig =
        widget.markerData.attributes?['TowerConfiguration'];
    final savedTowerDesign = widget.markerData.attributes?['TowerDesignCode'];

    if (kDebugMode) {
      print('📥 Saved display values:');
    }
    if (kDebugMode) {
      print('   TypeOfTower: "$savedTypeOfTower"');
    }
    if (kDebugMode) {
      print('   TowerConfiguration: "$savedTowerConfig"');
    }
    if (kDebugMode) {
      print('   VoltageClass: "$savedVoltageClass"');
    }
    if (kDebugMode) {
      print('');
    }

    // ✅ CONVERT DISPLAY VALUE → VID for dropdown matching
    if (kDebugMode) {
      print('🔄 Converting display text to VIDs:');
    }
    _typeOfTower = _getVidFromDisplayValue('TYPEOFTOWER', savedTypeOfTower);
    _typeOfEarthing =
        _getVidFromDisplayValue('TYPEOFEARTHING', savedTypeOfEarthing);
    _typeOfSoil = _getVidFromDisplayValue('TYPEOFSOIL', savedTypeOfSoil);
    _towerMake = _getVidFromDisplayValue('TOWER_MAKE', savedTowerMake);
    _towerExtensionDetails =
        _getVidFromDisplayValue('TOWEREXTENSIONDETAILS', savedTowerExtension);
    _towerLandType =
        _getVidFromDisplayValue('TOWERLANDTYPE', savedTowerLandType);
    _voltageClass = _getVidFromDisplayValue('VOLTAGE_CLASS', savedVoltageClass);
    _towerConfig =
        _getVidFromDisplayValue('TOWERCONFIGURATION', savedTowerConfig);
    _towerDesign = _getVidFromDisplayValue('TOWERDESIGNCODE', savedTowerDesign);

    if (kDebugMode) {
      print('');
    }
    if (kDebugMode) {
      print('✅ Restored VIDs:');
    }
    if (kDebugMode) {
      print('   _typeOfTower = $_typeOfTower');
    }
    if (kDebugMode) {
      print('   _towerConfig = $_towerConfig');
    }
    if (kDebugMode) {
      print('   _voltageClass = $_voltageClass');
    }
    if (kDebugMode) {
      print('');
    }

    // Restore display values for reference
    _dropdownDisplayValues['VOLTAGE_CLASS'] = savedVoltageClass ?? '';
    _dropdownDisplayValues['TOWERCONFIGURATION'] = savedTowerConfig ?? '';
    _dropdownDisplayValues['TOWERDESIGNCODE'] = savedTowerDesign ?? '';
    _dropdownDisplayValues['TYPEOFTOWER'] = savedTypeOfTower ?? '';
    _dropdownDisplayValues['TYPEOFEARTHING'] = savedTypeOfEarthing ?? '';
    _dropdownDisplayValues['TYPEOFSOIL'] = savedTypeOfSoil ?? '';
    _dropdownDisplayValues['TOWER_MAKE'] = savedTowerMake ?? '';
    _dropdownDisplayValues['TOWEREXTENSIONDETAILS'] = savedTowerExtension ?? '';
    _dropdownDisplayValues['TOWERLANDTYPE'] = savedTowerLandType ?? '';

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
      return '';
    }

    final vidMap = _vidToValueMaps[fieldName] ?? {};
    return vidMap[vid] ?? vid;
  }

  void _initializeControllers() {
    _departmentCodeController = TextEditingController(
      text: widget.markerData.attributes?['DepartmentCode'] ?? '',
    );
    _divisionController = TextEditingController(
      text: widget.markerData.attributes?['Division'] ?? '',
    );
    _towerNoController = TextEditingController(
      text: widget.markerData.attributes?['TowerNo'] ?? '',
    );
    _crossingNameController = TextEditingController(
      text: widget.markerData.attributes?['CrossingName'] ?? '',
    );
    _assetCodeController = TextEditingController(
      text: widget.markerData.attributes?['AssetCode'] ?? '',
    );
    _divisionCodeController = TextEditingController(
      text: widget.markerData.attributes?['DivisionCode'] ?? '',
    );
    _noOfCircuitsController = TextEditingController(
      text: (widget.markerData.attributes?['NO_OF_CIRCUITS'] ?? '0').toString(),
    );
    _startTowerDeptCodeController = TextEditingController(
      text: widget.markerData.attributes?['STARTTOWERDEPTCODE'] ?? '',
    );
  }

  void _initializeDropdowns() {
    _typeOfTower = null;
    _typeOfEarthing = null;
    _typeOfSoil = null;
    _towerMake = null;
    _towerExtensionDetails = null;
    _towerLandType = null;
    _voltageClass = null;
    _towerConfig = null;
    _towerDesign = null;
  }

  void _initializeCheckboxes() {
    _numberPlateAvailable =
        widget.markerData.attributes?['NumberPlateAvailable'] == 'true';
    _phasePlateAvailable =
        widget.markerData.attributes?['PhasePlateAvailable'] == 'true';
    _circuitePlateAvailable =
        widget.markerData.attributes?['CircuitePlateAvailable'] == 'true';
    _lineCrossAvailable =
        widget.markerData.attributes?['LineCrossAvailable'] == 'true';
    _crossingLineStrengthened =
        widget.markerData.attributes?['CrossingLineStrengthened'] == 'true';

    _groundWireAvailable =
        widget.markerData.attributes?['GroundWireAvailable'] == 'true';
    _antiClimbingDeviceAvailable =
        widget.markerData.attributes?['AntiClimbingDeviceAvailable'] == 'true';
    _dangerBoardAvailable =
        widget.markerData.attributes?['DangerBoardAvailable'] == 'true';
    _spaceAvailable = widget.markerData.attributes?['SpaceAvailable'] == 'true';
    _vibrationDamperAvailable =
        widget.markerData.attributes?['VibrationDamperAvailable'] == 'true';
    _stepBoltsAvailable =
        widget.markerData.attributes?['StepBoltsAvailable'] == 'true';
    _adssAvailable = widget.markerData.attributes?['AdssAvailable'] == 'true';
    _isRetainingWall =
        widget.markerData.attributes?['IsRetainingWall'] == 'true';
  }

  void _loadExistingPhotos() {
    if (widget.markerData.photos.isNotEmpty) {
      try {
        final base64Photos = widget.markerData.photos;

        if (kDebugMode) {
          print('📸 Loading ${base64Photos.length} photos from DB...');
        }

        setState(() {
          _towerPhotos = base64Photos
              .map((photoMap) {
                final base64Data =
                    photoMap is Map ? photoMap['base64Data'] as String? : null;
                final fileType = photoMap is Map
                    ? (photoMap['fileType'] as String? ?? 'jpg')
                    : 'jpg';
                if (base64Data == null || base64Data.isEmpty) {
                  return null;
                }

                try {
                  final bytes = base64Decode(base64Data);
                  final tempFile = File(
                      '${Directory.systemTemp.path}/temp_tower_${DateTime.now().millisecondsSinceEpoch}.$fileType');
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
          print('✅ Loaded ${_towerPhotos.length} photos from Base64');
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Error loading photos: $e');
        }
      }
    }
  }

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

  String _getFileExtension(String filePath) {
    final ext = filePath.split('.').last.toLowerCase();
    return ext == 'jpg' || ext == 'jpeg' ? 'jpg' : ext;
  }

  Future<List<Map<String, dynamic>>> _convertPhotosToBase64() async {
    final List<Map<String, dynamic>> photoDataList = [];

    for (int i = 0; i < _towerPhotos.length; i++) {
      final file = _towerPhotos[i];
      final fileSize = await file.length();

      if (kDebugMode) {
        print('📸 Converting photo ${i + 1}/${_towerPhotos.length}...');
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
          _towerPhotos.add(File(persistentPath));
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
          _towerPhotos.addAll(persistentPhotos);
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

  void _removePhoto(int index) {
    setState(() {
      _towerPhotos.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo removed'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 1),
      ),
    );
  }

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

  Future<void> _saveAttributes() async {
    final errors = <String>[];

    if (_validateRequired(_departmentCodeController.text, 'Department Code') !=
        null) {
      errors.add('Department Code is required');
    }
    if (_validateRequired(_divisionController.text, 'Division') != null) {
      errors.add('Division is required');
    }
    if (_validateNumber(_towerNoController.text, 'Tower No') != null) {
      errors.add('Tower No is required and must be a number');
    }
    if (_validateRequired(_crossingNameController.text, 'Crossing Name') !=
        null) {
      errors.add('Crossing Name is required');
    }
    if (_validateRequired(_assetCodeController.text, 'Asset Code') != null) {
      errors.add('Asset Code is required');
    }
    if (_validateRequired(_divisionCodeController.text, 'Division Code') !=
        null) {
      errors.add('Division Code is required');
    }

    // ==================== TRANSMISSION LINE VALIDATION (NEW) ====================
    if (_numberOfCircuits > 0) {
      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print(
            '🔍 Validating $_numberOfCircuits transmission line circuit(s)...');
      }

      for (int i = 0; i < _transmissionLines.length; i++) {
        final circuit = _transmissionLines[i];
        final circuitErrors = circuit.validate();

        if (circuitErrors.isNotEmpty) {
          if (kDebugMode) {
            print(
                '❌ Circuit ${i + 1} has ${circuitErrors.length} validation error(s):');
          }
          for (var err in circuitErrors) {
            if (kDebugMode) {
              print('   - $err');
            }
            errors.add('Circuit ${i + 1}: $err');
          }
        } else {
          if (kDebugMode) {
            print('✅ Circuit ${i + 1} is VALID');
          }
        }
      }
    }

    if (errors.isNotEmpty) {
      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('❌ Validation FAILED with ${errors.length} total error(s)');
      }
      if (kDebugMode) {
        print('');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '❌ Validation Errors:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 8),
                ...errors.take(10).map((e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        '• $e',
                        style: const TextStyle(fontSize: 11),
                      ),
                    )),
                if (errors.length > 10)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      '... and ${errors.length - 10} more errors',
                      style: const TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 8),
        ),
      );
      return; // ✅ STOP - Don't save if validation fails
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
        print('💾 SAVING TOWER ATTRIBUTES WITH CIRCUITS');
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
        print('⚡ Transmission Lines: $_numberOfCircuits circuits');
      }
      for (var tl in _transmissionLines) {
        if (kDebugMode) {
          print('   Circuit ${tl.sequence}: ${tl.lineName} (${tl.lineCode})');
        }
      }

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('🔄 Converting ${_towerPhotos.length} photos to Base64...');
      }
      final photoDataList = await _convertPhotosToBase64();
      if (kDebugMode) {
        print('✅ Converted ${photoDataList.length} photos');
      }

      // ✅ BUILD TRANSMISSION LINES DATA
      final transmissionLinesData =
          _transmissionLines.map((tl) => tl.toMap()).toList();

      final attributes = {
        'DepartmentCode': _departmentCodeController.text,
        'Division': _divisionController.text,
        'NO_OF_CIRCUITS': _numberOfCircuits,

        'VoltageClass': _dropdownDisplayValues['VOLTAGE_CLASS'] ?? '',
        'TowerConfiguration':
            _dropdownDisplayValues['TOWERCONFIGURATION'] ?? '',
        'TowerDesignCode': _dropdownDisplayValues['TOWERDESIGNCODE'] ?? '',
        'TypeOfTower': _dropdownDisplayValues['TYPEOFTOWER'] ?? '',
        'TypeOfEarthing': _dropdownDisplayValues['TYPEOFEARTHING'] ?? '',
        'TypeOfSoil': _dropdownDisplayValues['TYPEOFSOIL'] ?? '',
        'TowerMake': _dropdownDisplayValues['TOWER_MAKE'] ?? '',
        'TowerExtension': _dropdownDisplayValues['TOWEREXTENSIONDETAILS'] ?? '',
        'TowerLandType': _dropdownDisplayValues['TOWERLANDTYPE'] ?? '',
        'STARTTOWERDEPTCODE': _startTowerDeptCodeController.text,
        'TowerNo': _towerNoController.text,
        'NumberPlateAvailable': _numberPlateAvailable.toString(),
        'PhasePlateAvailable': _phasePlateAvailable.toString(),
        'CircuitePlateAvailable': _circuitePlateAvailable.toString(),
        'LineCrossAvailable': _lineCrossAvailable.toString(),
        'CrossingName': _crossingNameController.text,
        'CrossingLineStrengthened': _crossingLineStrengthened.toString(),
        'AssetCode': _assetCodeController.text,
        'DivisionCode': _divisionCodeController.text,
        'GroundWireAvailable': _groundWireAvailable.toString(),
        'AntiClimbingDeviceAvailable': _antiClimbingDeviceAvailable.toString(),
        'DangerBoardAvailable': _dangerBoardAvailable.toString(),
        'SpaceAvailable': _spaceAvailable.toString(),
        'VibrationDamperAvailable': _vibrationDamperAvailable.toString(),
        'StepBoltsAvailable': _stepBoltsAvailable.toString(),
        'AdssAvailable': _adssAvailable.toString(),
        'IsRetainingWall': _isRetainingWall.toString(),

        // ✅ ADD TRANSMISSION LINES DATA
        'TRANSMISSION_LINES': transmissionLinesData,
      };

      if (kDebugMode) {
        print('');
      }
      if (kDebugMode) {
        print('✅ Final attributes to be saved:');
      }
      if (kDebugMode) {
        print('   NO_OF_CIRCUITS: $_numberOfCircuits');
      }
      if (kDebugMode) {
        print('   TRANSMISSION_LINES: ${transmissionLinesData.length} lines');
      }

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
                '✅ Tower attributes with circuits saved locally\n⏳ Click sync to upload'),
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

  Future<String> _copyPhotoToPersistentStorage(File photoFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'tower_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(appDir.path, fileName);
      final savedFile = await photoFile.copy(savedPath);
      return savedFile.path;
    } catch (e) {
      return photoFile.path;
    }
  }

  Future<void> _deleteMarker() async {
    setState(() => _isLoading = true);

    try {
      await _databaseService.deleteMarker(widget.markerData.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Tower removed from offline data'),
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
                  const Icon(Icons.electric_bolt, color: Colors.red, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Tower Details',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

              // Text Fields Section
              Text(
                'Basic Information',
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
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _startTowerDeptCodeController,
                decoration: InputDecoration(
                  labelText: 'Start Tower Department Code',
                  hintText: 'e.g., DEPT-002 (Optional)',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  suffixIcon: _startTowerDeptCodeController.text.isNotEmpty
                      ? Icon(Icons.check_circle, color: Colors.green[600])
                      : null,
                ),
                onChanged: (_) =>
                    setState(() {}), // Update suffixIcon dynamically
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
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // Division Code
              TextField(
                controller: _divisionCodeController,
                decoration: InputDecoration(
                  labelText: 'Division Code *',
                  hintText: 'e.g., DIV-001',
                  prefixIcon: const Icon(Icons.code),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // ✅ NUMBER OF CIRCUITS SECTION (NEW)
              Text(
                'Transmission Line Circuits',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info, color: Colors.amber, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Enter the number of transmission line circuits on this tower (Max 4)',
                            //style: TextStyle(fontSize: 12),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noOfCircuitsController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.black, fontSize: 14),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        TextInputFormatter.withFunction(
                          (oldValue, newValue) {
                            final int? newInt = int.tryParse(newValue.text);
                            if (newInt != null && newInt <= 4) {
                              _updateNumberOfCircuits(newInt);
                              return newValue;
                            } else if (newValue.text.isEmpty) {
                              _updateNumberOfCircuits(0);
                              return newValue;
                            }
                            return oldValue;
                          },
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Number of Circuits *',
                        labelStyle: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        hintStyle: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                        hintText: '1-4',
                        prefixIcon: const Icon(Icons.numbers),
                        suffixIcon: _numberOfCircuits > 0
                            ? Chip(
                                label: Text('$_numberOfCircuits'),
                                backgroundColor: Colors.green,
                                labelStyle:
                                    const TextStyle(color: Colors.black),
                              )
                            : null,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ✅ TRANSMISSION LINE FORMS (DYNAMIC)
              if (_numberOfCircuits > 0) ...[
                const Text(
                  'Circuit Details',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _numberOfCircuits,
                  itemBuilder: (context, index) {
                    return TransmissionLineForm(
                      transmissionLine: _transmissionLines[index],
                      circuitNumber: index + 1,
                      departmentCode: _departmentCodeController.text,
                      division: _divisionController.text,
                      divisionCode: _divisionCodeController.text,
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],

              // ✅ VOLTAGE CLASS DROPDOWN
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

              // Tower Number
              TextField(
                controller: _towerNoController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Tower No *',
                  hintText: 'e.g., 42',
                  prefixIcon: const Icon(Icons.numbers),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // Tower Configuration Dropdown
              DropdownButtonFormField<String?>(
                value: _towerConfig,
                decoration: InputDecoration(
                  labelText: 'Tower Configuration *',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TOWERCONFIGURATION'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue =
                        _getDisplayValue('TOWERCONFIGURATION', value);
                    setState(() {
                      _towerConfig = value;
                      _dropdownDisplayValues['TOWERCONFIGURATION'] =
                          displayValue;
                    });
                    if (kDebugMode) {
                      print(
                          '✅ TOWERCONFIGURATION: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // Tower Design Dropdown
              DropdownButtonFormField<String?>(
                value: _towerDesign,
                decoration: InputDecoration(
                  labelText: 'Tower Design *',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TOWERDESIGNCODE'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue =
                        _getDisplayValue('TOWERDESIGNCODE', value);
                    setState(() {
                      _towerDesign = value;
                      _dropdownDisplayValues['TOWERDESIGNCODE'] = displayValue;
                    });
                    if (kDebugMode) {
                      print(
                          '✅ TOWERDESIGNCODE: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // Asset Code
              TextField(
                controller: _assetCodeController,
                decoration: InputDecoration(
                  labelText: 'Asset Code *',
                  hintText: 'e.g., AST-001',
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),

              // Crossing Name
              TextField(
                controller: _crossingNameController,
                decoration: InputDecoration(
                  labelText: 'Crossing Name *',
                  hintText: 'e.g., River/Road Crossing',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 20),

              // Configuration & Type Section
              Text(
                'Configuration & Type',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // Type of Tower Dropdown
              DropdownButtonFormField<String?>(
                value: _typeOfTower,
                decoration: InputDecoration(
                  labelText: 'Type of Tower *',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TYPEOFTOWER'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue = _getDisplayValue('TYPEOFTOWER', value);
                    setState(() {
                      _typeOfTower = value;
                      _dropdownDisplayValues['TYPEOFTOWER'] = displayValue;
                    });
                    if (kDebugMode) {
                      print('✅ TYPEOFTOWER: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // Type of Earthing Dropdown
              DropdownButtonFormField<String?>(
                value: _typeOfEarthing,
                decoration: InputDecoration(
                  labelText: 'Type of Earthing *',
                  prefixIcon: const Icon(Icons.electrical_services),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TYPEOFEARTHING'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue =
                        _getDisplayValue('TYPEOFEARTHING', value);
                    setState(() {
                      _typeOfEarthing = value;
                      _dropdownDisplayValues['TYPEOFEARTHING'] = displayValue;
                    });
                    if (kDebugMode) {
                      print(
                          '✅ TYPEOFEARTHING: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // Type of Soil Dropdown
              DropdownButtonFormField<String?>(
                value: _typeOfSoil,
                decoration: InputDecoration(
                  labelText: 'Type of Soil *',
                  prefixIcon: const Icon(Icons.terrain),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TYPEOFSOIL'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue = _getDisplayValue('TYPEOFSOIL', value);
                    setState(() {
                      _typeOfSoil = value;
                      _dropdownDisplayValues['TYPEOFSOIL'] = displayValue;
                    });
                    if (kDebugMode) {
                      print('✅ TYPEOFSOIL: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // Tower Make Dropdown
              DropdownButtonFormField<String?>(
                value: _towerMake,
                decoration: InputDecoration(
                  labelText: 'Tower Make *',
                  hintText: 'Select Tower Make',
                  prefixIcon: const Icon(Icons.business),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TOWER_MAKE'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue = _getDisplayValue('TOWER_MAKE', value);
                    setState(() {
                      _towerMake = value;
                      _dropdownDisplayValues['TOWER_MAKE'] = displayValue;
                    });
                    if (kDebugMode) {
                      print('✅ TOWER_MAKE: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // Tower Extension Details Dropdown
              DropdownButtonFormField<String?>(
                value: _towerExtensionDetails,
                decoration: InputDecoration(
                  labelText: 'Tower Extension Details *',
                  prefixIcon: const Icon(Icons.height),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TOWEREXTENSIONDETAILS'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue =
                        _getDisplayValue('TOWEREXTENSIONDETAILS', value);
                    setState(() {
                      _towerExtensionDetails = value;
                      _dropdownDisplayValues['TOWEREXTENSIONDETAILS'] =
                          displayValue;
                    });
                    if (kDebugMode) {
                      print(
                          '✅ TOWEREXTENSIONDETAILS: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 12),

              // Tower Land Type Dropdown
              DropdownButtonFormField<String?>(
                value: _towerLandType,
                decoration: InputDecoration(
                  labelText: 'Tower Land Type *',
                  prefixIcon: const Icon(Icons.landscape),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: _dropdownItems['TOWERLANDTYPE'] ?? [],
                onChanged: (value) {
                  if (value != null) {
                    final displayValue =
                        _getDisplayValue('TOWERLANDTYPE', value);
                    setState(() {
                      _towerLandType = value;
                      _dropdownDisplayValues['TOWERLANDTYPE'] = displayValue;
                    });
                    if (kDebugMode) {
                      print(
                          '✅ TOWERLANDTYPE: VID=$value → Display=$displayValue');
                    }
                  }
                },
              ),
              const SizedBox(height: 20),

              // Checkboxes Section - Plates & Crossing
              Text(
                'Plate & Crossing Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              CheckboxListTile(
                value: _numberPlateAvailable,
                onChanged: (value) {
                  setState(() => _numberPlateAvailable = value ?? false);
                },
                title: const Text('Number Plate Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _phasePlateAvailable,
                onChanged: (value) {
                  setState(() => _phasePlateAvailable = value ?? false);
                },
                title: const Text('Phase Plate Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _circuitePlateAvailable,
                onChanged: (value) {
                  setState(() => _circuitePlateAvailable = value ?? false);
                },
                title: const Text('Circuite Plate Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _lineCrossAvailable,
                onChanged: (value) {
                  setState(() => _lineCrossAvailable = value ?? false);
                },
                title: const Text('Line Cross Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _crossingLineStrengthened,
                onChanged: (value) {
                  setState(() => _crossingLineStrengthened = value ?? false);
                },
                title: const Text('Crossing Line Strengthened'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              const SizedBox(height: 20),

              // Additional Features Section
              Text(
                'Tower Features & Safety',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              CheckboxListTile(
                value: _groundWireAvailable,
                onChanged: (value) {
                  setState(() => _groundWireAvailable = value ?? false);
                },
                title: const Text('Ground Wire Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _antiClimbingDeviceAvailable,
                onChanged: (value) {
                  setState(() => _antiClimbingDeviceAvailable = value ?? false);
                },
                title: const Text('Anti Climbing Device Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _dangerBoardAvailable,
                onChanged: (value) {
                  setState(() => _dangerBoardAvailable = value ?? false);
                },
                title: const Text('Danger Board Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _spaceAvailable,
                onChanged: (value) {
                  setState(() => _spaceAvailable = value ?? false);
                },
                title: const Text('Space Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _vibrationDamperAvailable,
                onChanged: (value) {
                  setState(() => _vibrationDamperAvailable = value ?? false);
                },
                title: const Text('Vibration Damper Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _stepBoltsAvailable,
                onChanged: (value) {
                  setState(() => _stepBoltsAvailable = value ?? false);
                },
                title: const Text('Step Bolts Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _adssAvailable,
                onChanged: (value) {
                  setState(() => _adssAvailable = value ?? false);
                },
                title: const Text('ADSS Available'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              CheckboxListTile(
                value: _isRetainingWall,
                onChanged: (value) {
                  setState(() => _isRetainingWall = value ?? false);
                },
                title: const Text('Is Retaining Wall'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              const SizedBox(height: 20),

              // Photo Section
              Text(
                'Tower Photos',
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
                      '📸 ${_towerPhotos.length} photo(s) attached',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Photo grid display
              if (_towerPhotos.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _towerPhotos.length,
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
                              _towerPhotos[index],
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
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveAttributes,
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Save'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _deleteMarker,
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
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
    _startTowerDeptCodeController.dispose();
    _divisionController.dispose();
    _towerNoController.dispose();
    _crossingNameController.dispose();
    _assetCodeController.dispose();
    _divisionCodeController.dispose();
    _noOfCircuitsController.dispose();
    super.dispose();
  }
}
