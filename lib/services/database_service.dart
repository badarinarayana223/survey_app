import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import '../models/marker_data.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  /// ✅ OPTIMIZED: Proper initialization with version management
  Future<Database> _initDatabase() async {
    try {
      if (kDebugMode) {
        print('🔧 Initializing database...');
      }

      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/kptcl_survey.db';

      if (kDebugMode) {
        print('📁 Database path: $path');
      }

      // ✅ IMPORTANT: Version 2 includes 3-table normalized schema
      final database = await openDatabase(
        path,
        version: 2, // ✅ Changed from 1 to 2 for migration
        onCreate: _onCreate,
        onUpgrade: _onUpgrade, // ✅ Handles existing databases
      );

      if (kDebugMode) {
        print('✅ Database initialized successfully');
      }
      return database;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Database initialization error: $e');
      }
      rethrow;
    }
  }

  /// ✅ CREATE TABLES - All tables for normalized schema
  Future<void> _onCreate(Database db, int version) async {
    try {
      if (kDebugMode) {
        print('📝 Creating database tables (version $version)...');
      }

      // Main markers table - OPTIMIZED: no large TEXT fields
      await db.execute('''
        CREATE TABLE IF NOT EXISTS markers (
          id TEXT PRIMARY KEY,
          type TEXT NOT NULL,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          attributes TEXT,
          timestamp TEXT,
          isSynced INTEGER DEFAULT 0,
          linkedMarkerId TEXT,
          direction TEXT,
          syncedAt TEXT,
          serverSyncId TEXT,
          photoCount INTEGER DEFAULT 0,
          polylineLength INTEGER DEFAULT 0
        )
      ''');

      // NEW: Separate photos table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS marker_photos (
          id TEXT PRIMARY KEY,
          markerId TEXT NOT NULL,
          photoData TEXT NOT NULL,
          sequence INTEGER DEFAULT 0,
          createdAt TEXT NOT NULL,
          FOREIGN KEY(markerId) REFERENCES markers(id) ON DELETE CASCADE
        )
      ''');

      // NEW: Separate polylines table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS marker_polylines (
          id TEXT PRIMARY KEY,
          markerId TEXT NOT NULL,
          polylinePoints TEXT NOT NULL,
          FOREIGN KEY(markerId) REFERENCES markers(id) ON DELETE CASCADE
        )
      ''');

      // Sync queue table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS sync_queue (
          id TEXT PRIMARY KEY,
          markerId TEXT NOT NULL,
          action TEXT NOT NULL,
          markerData TEXT NOT NULL,
          createdAt TEXT NOT NULL,
          isSynced INTEGER NOT NULL DEFAULT 0,
          attempts INTEGER NOT NULL DEFAULT 0,
          lastAttempt TEXT,
          error TEXT,
          FOREIGN KEY(markerId) REFERENCES markers(id)
        )
      ''');

      // Create indexes
      await db.execute('CREATE INDEX IF NOT EXISTS idx_type ON markers(type)');
      await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_synced ON markers(isSynced)');
      await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_linkedMarkerId ON markers(linkedMarkerId)');
      await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_marker_photos ON marker_photos(markerId)');
      await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_marker_polylines ON marker_polylines(markerId)');
      await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_sync_queue_synced ON sync_queue(isSynced)');

      if (kDebugMode) {
        print('✅ Tables created successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error creating tables: $e');
      }
      rethrow;
    }
  }

  /// ✅ Handle database upgrades - MIGRATION FROM OLD SCHEMA
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    try {
      if (kDebugMode) {
        print('🔄 Database upgrade: version $oldVersion → $newVersion');
      }

      if (oldVersion < 2) {
        if (kDebugMode) {
          print(
              '📋 Upgrading from v1 to v2: Adding marker_photos and marker_polylines tables...');
        }

        // ✅ Check what old schema looks like
        List<Map<String, dynamic>> tableInfo = [];
        bool hasPhotosColumn = false;
        bool hasPolylineColumn = false;

        try {
          tableInfo = await db.rawQuery("PRAGMA table_info(markers)");
          hasPhotosColumn = tableInfo.any((col) => col['name'] == 'photos');
          hasPolylineColumn =
              tableInfo.any((col) => col['name'] == 'polylinePoints');

          if (kDebugMode) {
            print(
                '📊 Old schema columns: ${tableInfo.map((c) => c['name']).join(", ")}');
          }
          if (hasPhotosColumn) {
            if (kDebugMode) {
              print('  ✓ Has photos column (will migrate)');
            }
          }
          if (hasPolylineColumn) {
            if (kDebugMode) {
              print('  ✓ Has polylinePoints column (will migrate)');
            }
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Could not read old schema: $e');
          }
        }

        // ✅ Get all existing markers before schema change
        List<Map<String, dynamic>> oldMarkers = [];
        try {
          oldMarkers = await db.query('markers');
          if (kDebugMode) {
            print('📊 Found ${oldMarkers.length} markers to migrate');
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ No markers found: $e');
          }
        }

        // ✅ Step 1: Rename old markers table (backup)
        try {
          await db.execute('ALTER TABLE markers RENAME TO markers_old');
          if (kDebugMode) {
            print('✅ Renamed old markers table to markers_old');
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Could not rename table: $e');
          }
        }

        // ✅ Step 2: Create new schema with 3 tables
        try {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS markers (
              id TEXT PRIMARY KEY,
              type TEXT NOT NULL,
              latitude REAL NOT NULL,
              longitude REAL NOT NULL,
              attributes TEXT,
              timestamp TEXT,
              isSynced INTEGER DEFAULT 0,
              linkedMarkerId TEXT,
              direction TEXT,
              syncedAt TEXT,
              serverSyncId TEXT,
              photoCount INTEGER DEFAULT 0,
              polylineLength INTEGER DEFAULT 0
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS marker_photos (
              id TEXT PRIMARY KEY,
              markerId TEXT NOT NULL,
              photoData TEXT NOT NULL,
              sequence INTEGER DEFAULT 0,
              createdAt TEXT NOT NULL,
              FOREIGN KEY(markerId) REFERENCES markers(id) ON DELETE CASCADE
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS marker_polylines (
              id TEXT PRIMARY KEY,
              markerId TEXT NOT NULL,
              polylinePoints TEXT NOT NULL,
              FOREIGN KEY(markerId) REFERENCES markers(id) ON DELETE CASCADE
            )
          ''');

          if (kDebugMode) {
            print('✅ Created new marker_photos and marker_polylines tables');
          }
        } catch (e) {
          if (kDebugMode) {
            print('❌ Error creating new tables: $e');
          }
          rethrow;
        }

        // ✅ Step 3: Migrate data from old schema to new schema
        if (oldMarkers.isNotEmpty) {
          if (kDebugMode) {
            print('🔄 Migrating ${oldMarkers.length} markers to new schema...');
          }
          int migratedCount = 0;
          int photoCount = 0;
          int polylineCount = 0;

          for (var oldMarker in oldMarkers) {
            try {
              final id = oldMarker['id'] as String;

              // Insert into new compact markers table (skip photos/polylines)
              await db.insert('markers', {
                'id': id,
                'type': oldMarker['type'] ?? '',
                'latitude': (oldMarker['latitude'] as num?)?.toDouble() ?? 0.0,
                'longitude':
                    (oldMarker['longitude'] as num?)?.toDouble() ?? 0.0,
                'attributes': oldMarker['attributes'],
                'timestamp': oldMarker['timestamp'],
                'isSynced': oldMarker['isSynced'] ?? 0,
                'linkedMarkerId': oldMarker['linkedMarkerId'],
                'direction': oldMarker['direction'],
                'syncedAt': oldMarker['syncedAt'],
                'serverSyncId': oldMarker['serverSyncId'],
                'photoCount': 0,
                'polylineLength': 0,
              });
              migratedCount++;

              // ✅ Migrate photos if they exist in old schema
              if (hasPhotosColumn && oldMarker['photos'] != null) {
                try {
                  final photosData = oldMarker['photos'];
                  if (photosData is String && photosData.isNotEmpty) {
                    final photosJson = jsonDecode(photosData);
                    if (photosJson is List) {
                      for (int i = 0; i < photosJson.length; i++) {
                        await db.insert('marker_photos', {
                          'id': '${id}_photo_$i',
                          'markerId': id,
                          'photoData': jsonEncode(photosJson[i]),
                          'sequence': i,
                          'createdAt': DateTime.now().toIso8601String(),
                        });
                        photoCount++;
                      }
                    }
                  }
                } catch (e) {
                  if (kDebugMode) {
                    print('  ⚠️ Error migrating photos for $id: $e');
                  }
                }
              }

              // ✅ Migrate polylines if they exist in old schema
              if (hasPolylineColumn && oldMarker['polylinePoints'] != null) {
                try {
                  final polylineData = oldMarker['polylinePoints'];
                  if (polylineData is String && polylineData.isNotEmpty) {
                    await db.insert('marker_polylines', {
                      'id': '${id}_polyline',
                      'markerId': id,
                      'polylinePoints': polylineData,
                    });
                    polylineCount++;
                  }
                } catch (e) {
                  if (kDebugMode) {
                    print('  ⚠️ Error migrating polyline for $id: $e');
                  }
                }
              }
            } catch (e) {
              if (kDebugMode) {
                print('  ❌ Error migrating marker ${oldMarker['id']}: $e');
              }
            }
          }

          if (kDebugMode) {
            print(
                '✅ Migration complete: $migratedCount markers, $photoCount photos, $polylineCount polylines');
          }
        }

        // ✅ Step 4: Create indexes
        try {
          await db
              .execute('CREATE INDEX IF NOT EXISTS idx_type ON markers(type)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_synced ON markers(isSynced)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_linkedMarkerId ON markers(linkedMarkerId)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_marker_photos ON marker_photos(markerId)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_marker_polylines ON marker_polylines(markerId)');
          if (kDebugMode) {
            print('✅ Indexes created');
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Error creating indexes: $e');
          }
        }

        // ✅ Step 5: Drop old backup table
        try {
          await db.execute('DROP TABLE IF EXISTS markers_old');
          if (kDebugMode) {
            print('✅ Removed old markers_old table (cleanup)');
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Could not drop old table: $e');
          }
        }

        if (kDebugMode) {
          print('✅ Migration from v1 to v2 complete!');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error during upgrade: $e');
      }
      if (kDebugMode) {
        print('❌ Stack: ${StackTrace.current}');
      }
      rethrow;
    }
  }

  // ==================== MARKER OPERATIONS ====================

  /// ✅ INSERT marker with photos and polylines in separate tables
  Future<int> insertMarker(MarkerData markerData) async {
    try {
      final db = await database;
      if (kDebugMode) {
        print('💾 Saving marker: ${markerData.id}');
      }

      // ✅ Step 1: Insert compact marker record
      await db.insert(
        'markers',
        markerData.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      if (kDebugMode) {
        print('  ✅ Marker record saved');
      }

      // ✅ Step 2: Insert photos separately using new method
      if (markerData.photos.isNotEmpty) {
        final photoRecords = markerData.getPhotosForDatabase();
        for (var photoRecord in photoRecords) {
          await db.insert(
            'marker_photos',
            photoRecord,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        if (kDebugMode) {
          print('  ✅ ${photoRecords.length} photos saved');
        }
      } else {
        // Delete any existing photos for this marker
        await db.delete(
          'marker_photos',
          where: 'markerId = ?',
          whereArgs: [markerData.id],
        );
      }

      // ✅ Step 3: Insert polyline separately using new method
      if (markerData.polylinePoints != null &&
          markerData.polylinePoints!.isNotEmpty) {
        final polylineRecord = markerData.getPolylineForDatabase();
        if (polylineRecord != null) {
          await db.insert(
            'marker_polylines',
            polylineRecord,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          if (kDebugMode) {
            print(
                '  ✅ Polyline saved (${markerData.polylinePoints!.length} points)');
          }
        }
      } else {
        // Delete any existing polyline for this marker
        await db.delete(
          'marker_polylines',
          where: 'markerId = ?',
          whereArgs: [markerData.id],
        );
      }

      if (kDebugMode) {
        print('✅ Marker saved successfully (with photos and polylines)');
      }
      return 1;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error saving marker: $e');
      }
      rethrow;
    }
  }

  /// ✅ UPDATE marker (compact record + separate photos/polylines)
  Future<void> updateMarker(MarkerData markerData) async {
    try {
      final db = await database;

      if (kDebugMode) {
        print('🔄 Updating marker: ${markerData.id}');
      }

      // Update compact marker record
      await db.update(
        'markers',
        markerData.toMap(),
        where: 'id = ?',
        whereArgs: [markerData.id],
      );

      // Update photos
      if (markerData.photos.isNotEmpty) {
        // Delete old photos
        await db.delete(
          'marker_photos',
          where: 'markerId = ?',
          whereArgs: [markerData.id],
        );

        // Insert new photos
        final photoRecords = markerData.getPhotosForDatabase();
        for (var photoRecord in photoRecords) {
          await db.insert(
            'marker_photos',
            photoRecord,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      // Update polylines
      if (markerData.polylinePoints != null &&
          markerData.polylinePoints!.isNotEmpty) {
        // Delete old polyline
        await db.delete(
          'marker_polylines',
          where: 'markerId = ?',
          whereArgs: [markerData.id],
        );

        // Insert new polyline
        final polylineRecord = markerData.getPolylineForDatabase();
        if (polylineRecord != null) {
          await db.insert(
            'marker_polylines',
            polylineRecord,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      if (kDebugMode) {
        print('✅ Marker updated: ${markerData.id}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating marker: $e');
      }
      rethrow;
    }
  }

  /// ✅ DELETE marker with cascading cleanup
  Future<int> deleteMarker(String id) async {
    try {
      final db = await database;
      if (kDebugMode) {
        print('🗑️ Deleting marker: $id');
      }

      // Delete photos
      await db.delete(
        'marker_photos',
        where: 'markerId = ?',
        whereArgs: [id],
      );
      if (kDebugMode) {
        print('  ✅ Photos deleted');
      }

      // Delete polylines
      await db.delete(
        'marker_polylines',
        where: 'markerId = ?',
        whereArgs: [id],
      );
      if (kDebugMode) {
        print('  ✅ Polylines deleted');
      }

      // Delete marker record
      final result = await db.delete(
        'markers',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (kDebugMode) {
        print('✅ Marker and related data deleted');
      }
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error deleting marker: $e');
      }
      rethrow;
    }
  }

  /// Update marker sync status
  Future<int> updateMarkerSyncStatus(String id, bool isSynced) async {
    try {
      final db = await database;

      if (kDebugMode) {
        print('🔄 Updating sync status for: $id - $isSynced');
      }

      final result = await db.update(
        'markers',
        {
          'isSynced': isSynced ? 1 : 0,
          'syncedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      if (kDebugMode) {
        print('✅ Sync status updated');
      }
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating sync status: $e');
      }
      rethrow;
    }
  }

  /// ✅ GET single marker (COMPACT - no photos/polylines)
  Future<MarkerData?> getMarker(String markerId) async {
    try {
      final db = await database;
      final result = await db.query(
        'markers',
        where: 'id = ?',
        whereArgs: [markerId],
        columns: [
          'id',
          'type',
          'latitude',
          'longitude',
          'attributes',
          'timestamp',
          'isSynced',
          'linkedMarkerId',
          'direction',
          'syncedAt',
          'serverSyncId'
        ],
      );

      if (result.isEmpty) return null;
      return MarkerData.fromMap(result.first);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting marker: $e');
      }
      return null;
    }
  }

  // /// ✅ GET all markers (COMPACT - no photos/polylines)
  // /// Fast: Use for displaying marker list on map
  // Future<List<MarkerData>> getAllMarkers() async {
  //   try {
  //     final db = await database;

  //     print('📖 Fetching all markers (compact)...');

  //     // Query only essential columns
  //     final maps = await db.query(
  //       'markers',
  //       columns: [
  //         'id',
  //         'type',
  //         'latitude',
  //         'longitude',
  //         'attributes',
  //         'timestamp',
  //         'isSynced',
  //         'linkedMarkerId',
  //         'direction',
  //         'syncedAt',
  //         'serverSyncId'
  //       ],
  //     );

  //     final markers = List<MarkerData>.from(
  //       maps.map((map) => MarkerData.fromMap(map)),
  //     );

  //     print('✅ Fetched ${markers.length} markers (compact)');
  //     return markers;
  //   } catch (e) {
  //     print('❌ Error fetching markers: $e');
  //     return [];
  //   }
  // }

  Future<List<MarkerData>> getAllMarkers() async {
    try {
      final db = await database;

      if (kDebugMode) {
        print('📖 Fetching all markers with polylines...');
      }

      // Query base markers
      final maps = await db.query(
        'markers',
        columns: [
          'id',
          'type',
          'latitude',
          'longitude',
          'attributes',
          'timestamp',
          'isSynced',
          'linkedMarkerId',
          'direction',
          'syncedAt',
          'serverSyncId'
        ],
      );

      List<MarkerData> markers = [];

      // ✅ NEW: Load polylines for each marker that has them
      for (var map in maps) {
        var marker = MarkerData.fromMap(map);
        final markerId = map['id'] as String;

        // Load polyline if exists in marker_polylines table
        try {
          final polylines = await db.query(
            'marker_polylines',
            where: 'markerId = ?',
            whereArgs: [markerId],
          );

          if (polylines.isNotEmpty) {
            final polylineJson = polylines.first['polylinePoints'] as String?;
            if (polylineJson != null) {
              marker = marker.withPolylines(polylineJson);
              if (kDebugMode) {
                print(
                    '  ✅ Loaded polyline for $markerId (${polylineJson.length} chars)');
              }
            }
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Error loading polyline for $markerId: $e');
          }
        }

        markers.add(marker);
      }

      if (kDebugMode) {
        print('✅ Fetched ${markers.length} markers with polylines');
      }
      return markers;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching markers: $e');
      }
      return [];
    }
  }

  /// ✅ GET marker with FULL DATA (photos + polylines)
  /// Use when user taps a marker to view details
  Future<MarkerData?> getMarkerFull(String markerId) async {
    try {
      final db = await database;

      if (kDebugMode) {
        print('📖 Fetching full marker: $markerId');
      }

      // Step 1: Load base marker (compact)
      final result = await db.query(
        'markers',
        where: 'id = ?',
        whereArgs: [markerId],
        columns: [
          'id',
          'type',
          'latitude',
          'longitude',
          'attributes',
          'timestamp',
          'isSynced',
          'linkedMarkerId',
          'direction',
          'syncedAt',
          'serverSyncId'
        ],
      );

      if (result.isEmpty) {
        if (kDebugMode) {
          print('⚠️ Marker not found: $markerId');
        }
        return null;
      }

      var marker = MarkerData.fromMap(result.first);
      if (kDebugMode) {
        print('  ✅ Base marker loaded');
      }

      // Step 2: Load photos
      final photos = await db.query(
        'marker_photos',
        where: 'markerId = ?',
        whereArgs: [markerId],
        orderBy: 'sequence ASC',
      );
      if (photos.isNotEmpty) {
        marker = marker.withPhotos(photos);
        if (kDebugMode) {
          print('  ✅ Loaded ${photos.length} photos');
        }
      }

      // Step 3: Load polyline
      final polylines = await db.query(
        'marker_polylines',
        where: 'markerId = ?',
        whereArgs: [markerId],
      );
      if (polylines.isNotEmpty) {
        final polylineJson = polylines.first['polylinePoints'] as String;
        marker = marker.withPolylines(polylineJson);
        if (kDebugMode) {
          print('  ✅ Loaded polyline');
        }
      }

      if (kDebugMode) {
        print('✅ Full marker loaded: $markerId');
      }
      return marker;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting full marker: $e');
      }
      return null;
    }
  }

  /// Get markers by type
  Future<List<MarkerData>> getMarkersByType(String type) async {
    try {
      final db = await database;
      final result = await db.query(
        'markers',
        where: 'type = ?',
        whereArgs: [type],
        columns: [
          'id',
          'type',
          'latitude',
          'longitude',
          'attributes',
          'timestamp',
          'isSynced',
          'linkedMarkerId',
          'direction',
          'syncedAt',
          'serverSyncId'
        ],
      );
      return result.map((map) => MarkerData.fromMap(map)).toList();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting markers by type: $e');
      }
      return [];
    }
  }

  /// ✅ GET unsynced markers (COMPACT - no photos/polylines)
  Future<List<MarkerData>> getUnsyncedMarkers() async {
    try {
      final db = await database;
      final result = await db.query(
        'markers',
        where: 'isSynced = ?',
        whereArgs: [0],
        columns: [
          'id',
          'type',
          'latitude',
          'longitude',
          'attributes',
          'timestamp',
          'linkedMarkerId',
          'direction'
        ],
      );

      final markers = result.map((map) => MarkerData.fromMap(map)).toList();
      if (kDebugMode) {
        print('📊 Found ${markers.length} unsynced markers');
      }
      return markers;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting unsynced markers: $e');
      }
      return [];
    }
  }

  /// Get linked markers
  Future<List<MarkerData>> getLinkedMarkers(String linkedMarkerId) async {
    try {
      final db = await database;
      final result = await db.query(
        'markers',
        where: 'linkedMarkerId = ?',
        whereArgs: [linkedMarkerId],
        columns: [
          'id',
          'type',
          'latitude',
          'longitude',
          'attributes',
          'timestamp',
          'isSynced',
          'linkedMarkerId',
          'direction',
          'syncedAt',
          'serverSyncId'
        ],
      );
      return result.map((map) => MarkerData.fromMap(map)).toList();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting linked markers: $e');
      }
      return [];
    }
  }

  // ==================== SYNC QUEUE OPERATIONS ====================

  /// Add to sync queue
  Future<void> _addToSyncQueue(
    String markerId,
    String action,
    MarkerData markerData,
  ) async {
    try {
      final db = await database;
      final syncId = '${markerId}_${DateTime.now().millisecondsSinceEpoch}';

      await db.insert(
        'sync_queue',
        {
          'id': syncId,
          'markerId': markerId,
          'action': action,
          'markerData': jsonEncode(markerData.toJson()),
          'createdAt': DateTime.now().toIso8601String(),
          'isSynced': 0,
          'attempts': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      if (kDebugMode) {
        print('✅ Added to sync queue: $syncId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error adding to sync queue: $e');
      }
    }
  }

  /// Get pending sync requests
  Future<List<Map<String, dynamic>>> getPendingSyncRequests() async {
    try {
      final db = await database;
      return await db.query(
        'sync_queue',
        where: 'isSynced = ?',
        whereArgs: [0],
        orderBy: 'createdAt ASC',
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting pending sync requests: $e');
      }
      return [];
    }
  }

  /// Mark sync request as completed
  Future<void> markSyncRequestAsCompleted(String syncId) async {
    try {
      final db = await database;
      await db.update(
        'sync_queue',
        {
          'isSynced': 1,
          'lastAttempt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [syncId],
      );
      if (kDebugMode) {
        print('✅ Marked sync request as completed: $syncId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error marking sync request as completed: $e');
      }
    }
  }

  /// Mark marker as synced
  Future<void> markMarkerAsSynced(String markerId, String? serverSyncId) async {
    try {
      final db = await database;
      await db.update(
        'markers',
        {
          'isSynced': 1,
          'syncedAt': DateTime.now().toIso8601String(),
          if (serverSyncId != null) 'serverSyncId': serverSyncId,
        },
        where: 'id = ?',
        whereArgs: [markerId],
      );
      if (kDebugMode) {
        print('✅ Marked marker as synced: $markerId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error marking marker as synced: $e');
      }
    }
  }

  /// Record sync error
  Future<void> recordSyncError(String syncId, String error) async {
    try {
      final db = await database;

      // Get current attempts count
      final result = await db.rawQuery(
        'SELECT attempts FROM sync_queue WHERE id = ?',
        [syncId],
      );

      int currentAttempts = 0;
      if (result.isNotEmpty) {
        currentAttempts = (result.first['attempts'] as int?) ?? 0;
      }

      await db.update(
        'sync_queue',
        {
          'error': error,
          'attempts': currentAttempts + 1,
          'lastAttempt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [syncId],
      );
      if (kDebugMode) {
        print('⚠️ Recorded sync error for: $syncId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error recording sync error: $e');
      }
    }
  }

  // ==================== HELPER METHODS ====================

  /// Clear all data
  Future<void> clearAllData() async {
    try {
      final db = await database;
      await db.delete('marker_photos');
      await db.delete('marker_polylines');
      await db.delete('markers');
      await db.delete('sync_queue');
      if (kDebugMode) {
        print('✅ All data cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing data: $e');
      }
    }
  }

  /// Get marker count
  Future<int> getMarkerCount() async {
    try {
      final db = await database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM markers');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting marker count: $e');
      }
      return 0;
    }
  }

  /// Get synced marker count
  Future<int> getSyncedMarkerCount() async {
    try {
      final db = await database;
      final result = await db
          .rawQuery('SELECT COUNT(*) as count FROM markers WHERE isSynced = 1');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting synced marker count: $e');
      }
      return 0;
    }
  }

  /// Get unsynced marker count
  Future<int> getUnsyncedMarkerCount() async {
    try {
      final db = await database;
      final result = await db
          .rawQuery('SELECT COUNT(*) as count FROM markers WHERE isSynced = 0');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting unsynced marker count: $e');
      }
      return 0;
    }
  }

  /// Get sync queue count (unsynced markers)
  Future<int> getSyncQueueCount() async {
    try {
      final db = await database;

      final result = await db
          .rawQuery('SELECT COUNT(*) as count FROM markers WHERE isSynced = 0');

      final count = Sqflite.firstIntValue(result) ?? 0;
      if (kDebugMode) {
        print('📊 Pending sync count: $count');
      }
      return count;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting sync queue count: $e');
      }
      return 0;
    }
  }

  /// Close database
  Future<void> closeDatabase() async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
        if (kDebugMode) {
          print('🔐 Database closed');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error closing database: $e');
      }
    }
  }
}
