import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/picklist_data.dart';

class PickListDatabaseService {
  static final PickListDatabaseService _instance =
      PickListDatabaseService._internal();
  static Database? _database;

  factory PickListDatabaseService() {
    return _instance;
  }

  PickListDatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize picklist database
  Future<Database> _initDatabase() async {
    try {
      if (kDebugMode) {
        print('🔧 Initializing PickList database...');
      }

      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/kptcl_picklist.db';

      if (kDebugMode) {
        print('📁 PickList DB path: $path');
      }

      final database = await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );

      if (kDebugMode) {
        print('✅ PickList database initialized');
      }
      return database;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error initializing PickList DB: $e');
      }
      rethrow;
    }
  }

  /// Create picklist tables
  Future<void> _onCreate(Database db, int version) async {
    try {
      if (kDebugMode) {
        print('📝 Creating PickList tables...');
      }

      // Main picklist table
      // Composite key: (tableName, fieldName, vid)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS picklists (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          tableName TEXT NOT NULL,
          fieldName TEXT NOT NULL,
          vid TEXT NOT NULL,
          value TEXT NOT NULL,
          UNIQUE(tableName, fieldName, vid)
        )
      ''');

      // Sync metadata table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS picklist_sync_metadata (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          lastSyncTime TEXT,
          totalRecords INTEGER DEFAULT 0,
          createdAt TEXT
        )
      ''');

      // Create indexes for faster queries
      await db.execute('CREATE INDEX idx_tableName ON picklists(tableName)');
      await db.execute('CREATE INDEX idx_fieldName ON picklists(fieldName)');
      await db.execute(
          'CREATE INDEX idx_table_field ON picklists(tableName, fieldName)');

      if (kDebugMode) {
        print('✅ PickList tables created');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error creating PickList tables: $e');
      }
      rethrow;
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (kDebugMode) {
      print('🔄 PickList database upgraded from $oldVersion to $newVersion');
    }
  }

  /// Get dropdown items with VID as value and VALUE as display
  Future<List<DropdownMenuItem<String?>>> getDropdownMenuItems(
      String tableName, String fieldName) async {
    try {
      final db = await database;

      final results = await db.query(
        'picklists',
        where: 'tableName = ? AND fieldName = ?',
        whereArgs: [tableName, fieldName],
        orderBy: 'CAST(vid AS INTEGER) ASC, vid ASC',
      );

      // ✅ Create items: VID as value, VALUE as display
      final items = results.map((map) {
        final vid = map['vid'] as String?;
        final value = map['value'] as String?;

        return DropdownMenuItem<String?>(
          value: vid, // ← Use VID internally
          child: Text(value ?? vid ?? ''), // ← Display VALUE
        );
      }).toList();

      if (kDebugMode) {
        print('✅ Created ${items.length} dropdown items for $tableName');
      }
      return items;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting dropdown items: $e');
      }
      return [];
    }
  }

  /// Get a map of VID → VALUE for lookup
  Future<Map<String, String>> getVidToValueMap(
      String tableName, String fieldName) async {
    try {
      final db = await database;

      final results = await db.query(
        'picklists',
        where: 'tableName = ? AND fieldName = ?',
        whereArgs: [tableName, fieldName],
      );

      final map = <String, String>{};
      for (var row in results) {
        final vid = row['vid'] as String?;
        final value = row['value'] as String?;
        if (vid != null && value != null) {
          map[vid] = value; // VID → VALUE mapping
        }
      }

      if (kDebugMode) {
        print('✅ Created VID→VALUE map with ${map.length} items');
      }
      return map;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error creating VID map: $e');
      }
      return {};
    }
  }

  // ==================== PICKLIST OPERATIONS ====================

  /// Insert single picklist item
  Future<int> insertPickList(PickListValidation picklist) async {
    try {
      final db = await database;

      final result = await db.insert(
        'picklists',
        picklist.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      return result;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error inserting picklist: $e');
      }
      rethrow;
    }
  }

  /// Insert multiple picklists (batch)
  Future<int> insertPickListsSync(List<PickListValidation> picklists) async {
    try {
      final db = await database;

      if (kDebugMode) {
        print('📝 Inserting ${picklists.length} picklists...');
      }

      int inserted = 0;
      for (var picklist in picklists) {
        try {
          await db.insert(
            'picklists',
            picklist.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          inserted++;
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Error inserting picklist ${picklist.vid}: $e');
          }
        }
      }

      if (kDebugMode) {
        print('✅ Inserted $inserted/${picklists.length} picklists');
      }
      return inserted;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error in batch insert: $e');
      }
      rethrow;
    }
  }

  /// Get picklists by table and field
  Future<List<PickListValidation>> getPickListsByTableAndField(
      String tableName, String fieldName) async {
    try {
      final db = await database;

      final results = await db.query(
        'picklists',
        where: 'tableName = ? AND fieldName = ?',
        whereArgs: [tableName, fieldName],
        orderBy: 'CAST(vid AS INTEGER) ASC',
      );

      final picklists =
          results.map((map) => PickListValidation.fromMap(map)).toList();

      if (kDebugMode) {
        print(
            '✅ Fetched ${picklists.length} picklists for $tableName.$fieldName');
      }
      return picklists;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting picklists: $e');
      }
      return [];
    }
  }

  /// Get picklists by table only
  Future<List<PickListValidation>> getPickListsByTable(String tableName) async {
    try {
      final db = await database;

      final results = await db.query(
        'picklists',
        where: 'tableName = ?',
        whereArgs: [tableName],
      );

      return results.map((map) => PickListValidation.fromMap(map)).toList();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting picklists by table: $e');
      }
      return [];
    }
  }

  /// Get all picklists grouped by table and field
  Future<Map<String, Map<String, List<PickListValidation>>>>
      getAllPickListsGrouped() async {
    try {
      final db = await database;

      final results = await db.query('picklists');

      final Map<String, Map<String, List<PickListValidation>>> grouped = {};

      for (var map in results) {
        final picklist = PickListValidation.fromMap(map);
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

      if (kDebugMode) {
        print('✅ Loaded ${results.length} picklists in ${grouped.length} tables');
      }
      return grouped;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting grouped picklists: $e');
      }
      return {};
    }
  }

  /// Get dropdown values for a specific field
  Future<List<String>> getDropdownValues(
      String tableName, String fieldName) async {
    try {
      final picklists = await getPickListsByTableAndField(tableName, fieldName);
      return picklists.map((p) => p.vid ?? '').toList();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting dropdown values: $e');
      }
      return [];
    }
  }

  /// Get dropdown items with display values
  Future<List<Map<String, String>>> getDropdownItems(
      String tableName, String fieldName) async {
    try {
      final picklists = await getPickListsByTableAndField(tableName, fieldName);
      return picklists
          .map((p) => {
                'code': p.vid ?? '',
                'value': p.value ?? '',
              })
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting dropdown items: $e');
      }
      return [];
    }
  }

  /// Clear all picklists
  Future<void> clearAllPickLists() async {
    try {
      final db = await database;

      if (kDebugMode) {
        print('🗑️ Clearing all picklists...');
      }

      await db.delete('picklists');

      if (kDebugMode) {
        print('✅ All picklists cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing picklists: $e');
      }
      rethrow;
    }
  }

  /// Get picklist count
  Future<int> getPickListCount() async {
    try {
      final db = await database;

      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM picklists',
      );

      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting picklist count: $e');
      }
      return 0;
    }
  }

  // ==================== SYNC METADATA ====================

  /// Update sync metadata
  Future<void> updateSyncMetadata({
    required DateTime lastSyncTime,
    required int totalRecords,
  }) async {
    try {
      final db = await database;

      if (kDebugMode) {
        print('📝 Updating sync metadata...');
      }

      // Delete old metadata
      await db.delete('picklist_sync_metadata');

      // Insert new metadata
      await db.insert(
        'picklist_sync_metadata',
        {
          'lastSyncTime': lastSyncTime.toIso8601String(),
          'totalRecords': totalRecords,
          'createdAt': DateTime.now().toIso8601String(),
        },
      );
      if (kDebugMode) {
        print('✅ Sync metadata updated');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating sync metadata: $e');
      }
    }
  }

  /// Get sync metadata
  Future<Map<String, dynamic>?> getSyncMetadata() async {
    try {
      final db = await database;

      final results = await db.query('picklist_sync_metadata', limit: 1);

      if (results.isEmpty) {
        return null;
      }

      return results.first;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting sync metadata: $e');
      }
      return null;
    }
  }

  /// Close database
  Future<void> closeDatabase() async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
        if (kDebugMode) {
          print('🔐 PickList database closed');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error closing database: $e');
      }
    }
  }
}
