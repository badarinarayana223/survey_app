import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:kptcl_survey/services/config_service.dart';
import 'package:kptcl_survey/services/picklist_database_service.dart';
import '../models/picklist_data.dart';

class PickListApiService {
  static final PickListApiService _instance = PickListApiService._internal();
  late String _baseUrl;
  final PickListDatabaseService _databaseService = PickListDatabaseService();
  String _apiUrl = '';

  Future<void> init() async {
    _apiUrl = await ConfigService.getApiUrl();
    if (_baseUrl.isEmpty) {
      _baseUrl = _apiUrl;
    }
    print('🔗 Loaded PickList API URL: $_apiUrl');
  }

  // ✅ Async initialization - CALL THIS AFTER LOGIN
  static Future<PickListApiService> initializeAsync() async {
    await _instance.init();
    print('✅ PickListApiService initialized with URL: ${_instance._baseUrl}');
    return _instance;
  }

  // ✅ Get singleton instance
  static PickListApiService getInstance() {
    return _instance;
  }

  factory PickListApiService({String? baseUrl}) {
    if (baseUrl != null) {
      _instance._baseUrl = baseUrl;
    } else {
      // Default URL
      if (defaultTargetPlatform == TargetPlatform.android) {
        _instance._baseUrl = _instance._apiUrl;
      } else {
        _instance._baseUrl = _instance._apiUrl;
      }
    }

    print('✅ PickList API Base URL: ${_instance._baseUrl}');
    return _instance;
  }

  PickListApiService._internal();

  // ==================== API ENDPOINTS ====================

  /// Get all picklists from server
  Future<Map<String, Map<String, List<PickListValidation>>>?>
      getAllPickLists() async {
    try {
      print('🌐 Fetching all picklists from server...');

      final url = '$_baseUrl/Markers/GetDropDowns';
      print('📤 GET URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final apiResponse = PickListResponse.fromJson(responseData);

        if (apiResponse.success && apiResponse.data != null) {
          // Parse the response data
          final List<dynamic> picklistsJson = apiResponse.data is List
              ? apiResponse.data
              : (apiResponse.data is Map ? [apiResponse.data] : []);

          final List<PickListValidation> allPicklists = picklistsJson
              .map((item) =>
                  PickListValidation.fromJson(item as Map<String, dynamic>))
              .toList();

          // Group by table and field
          final Map<String, Map<String, List<PickListValidation>>> grouped = {};
          for (var picklist in allPicklists) {
            final table = picklist.tableName ?? 'Unknown';
            final field = picklist.fieldName ?? 'Unknown';

            if (!grouped.containsKey(table)) {
              grouped[table] = {};
            }
            if (!grouped[table]!.containsKey(field)) {
              grouped[table]![field] = [];
            }
            grouped[table]![field]!.add(picklist);
          }

          print('✅ Fetched ${allPicklists.length} picklists');
          return grouped;
        }
      }

      print('❌ Failed to fetch picklists: ${response.statusCode}');
      print('📄 Response: ${response.body}');
      return null;
    } catch (e) {
      print('❌ Error fetching picklists: $e');
      return null;
    }
  }

  /// Get dropdown items (VID → VALUE)
  Future<List<DropdownMenuItem<String?>>> getDropdownMenuItems(
      String tableName, String fieldName) async {
    try {
      print('🌐 Fetching dropdown items for: $tableName.$fieldName');

      final url = '$_baseUrl/Markers/$tableName/$fieldName';
      print('📤 GET URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final apiResponse = PickListResponse.fromJson(responseData);

        if (apiResponse.success && apiResponse.data != null) {
          final picklistsJson = (apiResponse.data as List)
              .map((item) =>
                  PickListValidation.fromJson(item as Map<String, dynamic>))
              .toList();

          // ✅ Create items: VID as value, VALUE as display
          final items = picklistsJson
              .map((p) => DropdownMenuItem<String?>(
                    value: p.vid, // ← Use VID internally
                    child: Text(p.value ?? p.vid ?? ''), // ← Display VALUE
                  ))
              .toList();

          print('✅ Fetched ${items.length} dropdown items');
          return items;
        }
      }

      return [];
    } catch (e) {
      print('❌ Error fetching dropdown items: $e');
      return [];
    }
  }

  /// Get picklists by table name
  Future<List<PickListValidation>?> getPickListsByTable(
      String tableName) async {
    try {
      print('🌐 Fetching picklists for table: $tableName');

      final url = '$_baseUrl/picklist/$tableName';
      print('📤 GET URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final apiResponse = PickListResponse.fromJson(responseData);

        if (apiResponse.success && apiResponse.data != null) {
          final picklists = (apiResponse.data as List)
              .map((item) =>
                  PickListValidation.fromJson(item as Map<String, dynamic>))
              .toList();

          print(
              '✅ Fetched ${picklists.length} picklists for table: $tableName');
          return picklists;
        }
      }

      print('❌ Failed to fetch picklists: ${response.statusCode}');
      return null;
    } catch (e) {
      print('❌ Error fetching picklists: $e');
      return null;
    }
  }

  /// Get picklists by table and field
  Future<List<PickListValidation>?> getPickListsByTableAndField(
      String tableName, String fieldName) async {
    try {
      print('🌐 Fetching picklists for: $tableName.$fieldName');

      final url = '$_baseUrl/picklist/$tableName/$fieldName';
      print('📤 GET URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final apiResponse = PickListResponse.fromJson(responseData);

        if (apiResponse.success && apiResponse.data != null) {
          final picklists = (apiResponse.data as List)
              .map((item) =>
                  PickListValidation.fromJson(item as Map<String, dynamic>))
              .toList();

          print('✅ Fetched ${picklists.length} picklists');
          return picklists;
        }
      }

      return null;
    } catch (e) {
      print('❌ Error fetching picklists: $e');
      return null;
    }
  }

  // ==================== SYNC OPERATIONS ====================

  /// Sync all picklists from server to local database
  Future<bool> syncAllPickLists() async {
    try {
      print('\n╔════════════════════════════════════════╗');
      print('║ PICKLIST SYNCHRONIZATION STARTED       ║');
      print('╚════════════════════════════════════════╝');

      // Step 1: Fetch from server
      print('\n📥 Step 1: Fetching picklists from server...');
      final groupedPicklists = await getAllPickLists();

      if (groupedPicklists == null || groupedPicklists.isEmpty) {
        print('❌ Failed to fetch picklists from server');
        return false;
      }

      // Step 2: Flatten and prepare for insertion
      print('\n💾 Step 2: Preparing data for insertion...');
      final allPicklists = <PickListValidation>[];
      groupedPicklists.forEach((table, fields) {
        fields.forEach((field, picklists) {
          allPicklists.addAll(picklists);
        });
      });

      print('   Total picklists to insert: ${allPicklists.length}');

      // Step 3: Clear old data
      print('\n🗑️ Step 3: Clearing old picklists...');
      await _databaseService.clearAllPickLists();

      // Step 4: Insert all picklists
      print('\n📝 Step 4: Inserting picklists to local DB...');
      final inserted = await _databaseService.insertPickListsSync(allPicklists);

      if (inserted == 0) {
        print('❌ Failed to insert picklists');
        return false;
      }

      // Step 5: Update sync metadata
      print('\n📊 Step 5: Updating sync metadata...');
      await _databaseService.updateSyncMetadata(
        lastSyncTime: DateTime.now(),
        totalRecords: inserted,
      );

      // Step 6: Verify
      print('\n✅ Step 6: Verifying sync...');
      final localCount = await _databaseService.getPickListCount();
      print('   Local DB count: $localCount');
      print('   Inserted: $inserted');

      print('\n╔════════════════════════════════════════╗');
      print('║ ✅ SYNC COMPLETED SUCCESSFULLY!        ║');
      print('╚════════════════════════════════════════╝\n');

      return true;
    } catch (e) {
      print('❌ Sync error: $e');
      print('╚════════════════════════════════════════╝\n');
      return false;
    }
  }

  /// Sync specific table
  Future<bool> syncPickListTable(String tableName) async {
    try {
      print('🔄 Syncing picklist table: $tableName');

      final picklists = await getPickListsByTable(tableName);

      if (picklists == null || picklists.isEmpty) {
        print('⚠️ No picklists found for table: $tableName');
        return false;
      }

      await _databaseService.insertPickListsSync(picklists);
      print('✅ Synced $tableName: ${picklists.length} items');

      return true;
    } catch (e) {
      print('❌ Error syncing picklist table: $e');
      return false;
    }
  }

  /// Check if sync is needed
  Future<bool> isSyncNeeded() async {
    try {
      final metadata = await _databaseService.getSyncMetadata();

      if (metadata == null) {
        print('ℹ️ No sync metadata found - sync needed');
        return true;
      }

      final lastSyncTime = DateTime.parse(metadata['lastSyncTime'] as String);
      final now = DateTime.now();
      final hoursSinceSync = now.difference(lastSyncTime).inHours;

      print('📊 Last sync: ${lastSyncTime.toLocal()}');
      print('   Hours since sync: $hoursSinceSync');

      // Sync needed if more than 24 hours have passed
      return hoursSinceSync > 24;
    } catch (e) {
      print('⚠️ Error checking sync status: $e');
      return true; // Default to needing sync on error
    }
  }
}
