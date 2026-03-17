import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/picklist_data.dart';
import 'picklist_database_service.dart';
import 'picklist_api_service.dart';

class PickListService {
  static final PickListService _instance = PickListService._internal();
  final PickListDatabaseService _databaseService = PickListDatabaseService();
  final PickListApiService _apiService = PickListApiService();

  final Map<String, Map<String, Map<String, String>>> _vidToValueMaps = {};

  final _picklistsController =
  StreamController<Map<String, Map<String, List<PickListValidation>>>>.broadcast();

  Stream<Map<String, Map<String, List<PickListValidation>>>> get picklistsStream =>
      _picklistsController.stream;

  factory PickListService() {
    return _instance;
  }

  PickListService._internal();

  // ==================== PUBLIC METHODS ====================

  Future<String> getDisplayValue(
      String tableName, String fieldName, String? vid) async {
    if (vid == null || vid.isEmpty) return '';

    try {
      // Try cache first
      if (_vidToValueMaps.containsKey(tableName) &&
          _vidToValueMaps[tableName]!.containsKey(fieldName)) {
        final map = _vidToValueMaps[tableName]![fieldName]!;
        return map[vid] ?? vid;
      }

      // Get from database
      final map = await _databaseService.getVidToValueMap(tableName, fieldName);

      // ✅ Cache it
      if (!_vidToValueMaps.containsKey(tableName)) {
        _vidToValueMaps[tableName] = {};
      }
      _vidToValueMaps[tableName]![fieldName] = map;

      return map[vid] ?? vid;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting display value: $e');
      }
      return vid;
    }
  }

  /// Get dropdown menu items (display VALUE, use VID)
  Future<List<DropdownMenuItem<String?>>> getDropdownMenuItems(
      String tableName, String fieldName) async {
    try {
      // Try database first
      final dbItems =
      await _databaseService.getDropdownMenuItems(tableName, fieldName);
      if (dbItems.isNotEmpty) {
        return dbItems;
      }
      return [];
      // Fall back to AP
      // return await _apiService.getDropdownMenuItems(tableName, fieldName);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting dropdown items: $e');
      }
      return [];
    }
  }
  Future<Map<String, String>> getVidToValueMap(
      String tableName, String fieldName) async {
    // Check cache
    if (_vidToValueMaps.containsKey(tableName) &&
        _vidToValueMaps[tableName]!.containsKey(fieldName)) {
      return _vidToValueMaps[tableName]![fieldName]!;
    }

    // Get from database
    final map = await _databaseService.getVidToValueMap(tableName, fieldName);

    // Cache it
    if (!_vidToValueMaps.containsKey(tableName)) {
      _vidToValueMaps[tableName] = {};
    }
    _vidToValueMaps[tableName]![fieldName] = map;

    return map;
  }


  /// Get dropdown values for a field
  Future<List<String>> getDropdownValues(String tableName, String fieldName) async {
    return await _databaseService.getDropdownValues(tableName, fieldName);
  }

  /// Get dropdown items with display values
  Future<List<Map<String, String>>> getDropdownItems(
      String tableName, String fieldName) async {
    return await _databaseService.getDropdownItems(tableName, fieldName);
  }

  /// Get all picklists grouped
  Future<Map<String, Map<String, List<PickListValidation>>>> getAllPickLists() async {
    return await _databaseService.getAllPickListsGrouped();
  }

  /// Get picklists by table and field
  Future<List<PickListValidation>> getPickListsByTableAndField(
      String tableName, String fieldName) async {
    return await _databaseService.getPickListsByTableAndField(tableName, fieldName);
  }

  /// Sync all picklists from server


  /// Sync all picklists from server to local database
  Future<bool> syncPickLists() async {
    try {
      if (kDebugMode) {
        print('\n╔════════════════════════════════════════╗');
      }
      if (kDebugMode) {
        print('║ PICKLIST SYNCHRONIZATION STARTED       ║');
      }
      if (kDebugMode) {
        print('╚════════════════════════════════════════╝');
      }

      // Fetch from server
      final groupedPicklists = await _apiService.getAllPickLists();

      if (groupedPicklists == null || groupedPicklists.isEmpty) {
        if (kDebugMode) {
          print('❌ Failed to fetch picklists from server');
        }
        return false;
      }

      // Flatten and prepare
      final allPicklists = <PickListValidation>[];
      groupedPicklists.forEach((table, fields) {
        fields.forEach((field, picklists) {
          allPicklists.addAll(picklists);
        });
      });

      if (kDebugMode) {
        print('   Total picklists to insert: ${allPicklists.length}');
      }

      // Clear old data
      await _databaseService.clearAllPickLists();

      // Insert new
      final inserted =
      await _databaseService.insertPickListsSync(allPicklists);

      if (inserted == 0) {
        return false;
      }

      // ✅ Clear cache after sync
      _vidToValueMaps.clear();

      // Update metadata
      await _databaseService.updateSyncMetadata(
        lastSyncTime: DateTime.now(),
        totalRecords: inserted,
      );

      if (kDebugMode) {
        print('\n╔════════════════════════════════════════╗');
      }
      if (kDebugMode) {
        print('║ ✅ SYNC COMPLETED SUCCESSFULLY!        ║');
      }
      if (kDebugMode) {
        print('╚════════════════════════════════════════╝\n');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sync error: $e');
      }
      return false;
    }
  }


  /// Sync specific table
  Future<bool> syncPickListTable(String tableName) async {
    try {
      final success = await _apiService.syncPickListTable(tableName);
      if (success) {
        final picklists = await _databaseService.getAllPickListsGrouped();
        _picklistsController.add(picklists);
      }
      return success;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error syncing picklist table: $e');
      }
      return false;
    }
  }

  /// Check if sync is needed
  Future<bool> isSyncNeeded() async {
    return await _apiService.isSyncNeeded();
  }

  /// Get sync metadata
  Future<Map<String, dynamic>?> getSyncMetadata() async {
    return await _databaseService.getSyncMetadata();
  }

  /// Initialize picklists (load from local DB)
  Future<void> initializePickLists() async {
    try {
      if (kDebugMode) {
        print('🚀 Initializing picklists from local DB...');
      }

      final picklists = await _databaseService.getAllPickListsGrouped();
      _picklistsController.add(picklists);

      final count = await _databaseService.getPickListCount();
      if (kDebugMode) {
        print('✅ Loaded $count picklists from local DB');
      }

      // Check if sync is needed
      if (await isSyncNeeded()) {
        if (kDebugMode) {
          print('📦 PickList sync recommended (24h+ since last sync)');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error initializing picklists: $e');
      }
    }
  }

  void dispose() {
    _picklistsController.close();
  }
}