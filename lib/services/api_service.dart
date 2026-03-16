import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:kptcl_survey/services/config_service.dart';
import '../models/marker_data.dart';
import 'database_service.dart';

enum SyncStatus { idle, syncing, synced, failed }

class ApiService {
  static final ApiService _instance = ApiService._internal();
  late String _baseUrl;
  final DatabaseService _databaseService = DatabaseService();
  final Connectivity _connectivity = Connectivity();
  SyncStatus _syncStatus = SyncStatus.idle;
  String _apiUrl = '';
  final _syncStatusController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;

  static const int MAX_RETRIES = 3;
  static const Duration RETRY_DELAY = Duration(seconds: 2);

  bool _backendAvailable = false;
  bool _autoSyncRunning = false;

  Future<void> init() async {
    _apiUrl = await ConfigService.getApiUrl();
    if (_baseUrl.isEmpty) {
      _baseUrl = _apiUrl;
    }
    print('🔗 Loaded API URL: $_apiUrl');
  }

  // ✅ Simple factory
  factory ApiService({String? baseUrl}) {
    if (baseUrl != null) {
      _instance._baseUrl = baseUrl;
    }
    return _instance;
  }

  // ✅ Private constructor
  ApiService._internal() {
    _baseUrl = '';
  }
  static Future<ApiService> initializeAsync() async {
    await _instance.init();
    print('✅ ApiService initialized with URL: ${_instance._baseUrl}');
    return _instance;
  }

  static ApiService getInstance() {
    return _instance;
  }

  // ==================== BACKEND CHECK ====================

  Future<void> checkBackendAvailability() async {
    try {
      print('🔍 Checking backend availability at: $_baseUrl');

      final healthUrl = '$_baseUrl/markers/health';
      print('🔗 Health check URL: $healthUrl');

      final response = await http.get(
        Uri.parse(healthUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException(
              'Backend health check timed out after 5 seconds');
        },
      );

      if (response.statusCode == 200) {
        print('✅ Backend is available!');
        print('📄 Response: ${response.body}');
        _backendAvailable = true;
      } else {
        print('⚠️ Backend returned error: ${response.statusCode}');
        print('📄 Response: ${response.body}');
        _backendAvailable = false;
      }
    } on SocketException catch (e) {
      print('⚠️ Network error (backend unavailable): ${e.message}');
      _backendAvailable = false;
    } on TimeoutException catch (e) {
      print('⚠️ Connection timeout: ${e.message}');
      _backendAvailable = false;
    } on HandshakeException catch (e) {
      print('⚠️ SSL/TLS error: ${e.message}');
      _backendAvailable = false;
    } catch (e) {
      print('⚠️ Unexpected error during backend check: $e');
      _backendAvailable = false;
    }
  }

  bool get isBackendAvailable => _backendAvailable;

  // ==================== API ENDPOINTS ====================

  /// CREATE MARKER - POST /api/markers
  /// ✅ WITH FULL ERROR RESPONSE CAPTURE
  Future<bool> createMarker(MarkerData markerData) async {
    try {
      if (!_backendAvailable) {
        print('📱 Backend unavailable - saving marker locally only');
        await _databaseService
            .insertMarker(markerData.copyWith(isSynced: false));
        return true;
      }

      if (!await _isOnline()) {
        print('📱 Offline - saving marker locally: ${markerData.id}');
        await _databaseService
            .insertMarker(markerData.copyWith(isSynced: false));
        return true;
      }

      print('🌐 Creating marker online: ${markerData.id}');

      final createUrl = '$_baseUrl/markers';
      print('📤 POST URL: $createUrl');

      final requestBody = jsonEncode(markerData.toJson());
      print('📦 Full Request Body:');
      print(requestBody);
      print('');

      final response = await _retryOperation(() => http.post(
            Uri.parse(createUrl),
            headers: {
              'Content-Type': 'application/json',
            },
            body: requestBody,
          ));

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Headers: ${response.headers}');
      print('📥 FULL Response Body:');
      print(response.body);
      print('');

      if (response.statusCode == 201 || response.statusCode == 200) {
        print('✅ Marker created online: ${markerData.id}');
        await _databaseService.insertMarker(
          markerData.copyWith(isSynced: true),
        );

        try {
          final responseData = jsonDecode(response.body);
          final serverId = responseData['data']?['id'] ??
              responseData['data']?['markerId'] ??
              responseData['id'] ??
              markerData.id;
          await _databaseService.markMarkerAsSynced(markerData.id, serverId);
          print('✅ Marked as synced with server ID: $serverId');
        } catch (e) {
          print('⚠️ Could not extract server ID: $e');
        }

        return true;
      } else if (response.statusCode == 400) {
        print('❌ BAD REQUEST (400) - Validation Error');
        try {
          final errorData = jsonDecode(response.body);
          print('❌ Error details: ${jsonEncode(errorData)}');

          if (errorData['errors'] != null) {
            print('❌ Validation Errors:');
            errorData['errors'].forEach((key, value) {
              print('   - $key: $value');
            });
          }
          if (errorData['message'] != null) {
            print('❌ Message: ${errorData['message']}');
          }
        } catch (e) {
          print('❌ Error response (not JSON): ${response.body}');
        }

        await _databaseService
            .insertMarker(markerData.copyWith(isSynced: false));
        return false;
      } else {
        print('⚠️ Server returned ${response.statusCode}');
        await _databaseService
            .insertMarker(markerData.copyWith(isSynced: false));
        return false;
      }
    } catch (e) {
      print('❌ Exception creating marker: $e');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Stack trace:');
      print(StackTrace.current);
      await _databaseService.insertMarker(markerData.copyWith(isSynced: false));
      return false;
    }
  }

  /// UPDATE MARKER - PUT /api/markers/{id}
  Future<bool> updateMarker(MarkerData markerData) async {
    try {
      if (!_backendAvailable) {
        print('📱 Backend unavailable - updating marker locally only');
        await _databaseService
            .updateMarker(markerData.copyWith(isSynced: false));
        return true;
      }

      if (!await _isOnline()) {
        print('📱 Offline - updating marker locally: ${markerData.id}');
        await _databaseService
            .updateMarker(markerData.copyWith(isSynced: false));
        return true;
      }

      print('🌐 Updating marker online: ${markerData.id}');

      final updateUrl = '$_baseUrl/markers/${markerData.id}';
      print('📤 PUT URL: $updateUrl');

      final requestBody = jsonEncode(markerData.toJson());
      print('📦 Request Body: $requestBody');

      final response = await _retryOperation(() => http.put(
            Uri.parse(updateUrl),
            headers: {
              'Content-Type': 'application/json',
            },
            body: requestBody,
          ));

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Marker updated online: ${markerData.id}');
        await _databaseService
            .updateMarker(markerData.copyWith(isSynced: true));
        await _databaseService.markMarkerAsSynced(markerData.id, null);
        return true;
      } else {
        print('⚠️ Update returned ${response.statusCode}');
        await _databaseService
            .updateMarker(markerData.copyWith(isSynced: false));
        return false;
      }
    } catch (e) {
      print('❌ Error updating marker: $e');
      await _databaseService.updateMarker(markerData.copyWith(isSynced: false));
      return false;
    }
  }

  /// DELETE MARKER - DELETE /api/markers/{id}
  Future<bool> deleteMarker(String markerId) async {
    try {
      if (!_backendAvailable) {
        print(
            '📱 Backend unavailable - deleting marker locally only (NO HANG!)');
        await _databaseService.deleteMarker(markerId);
        return true;
      }

      if (!await _isOnline()) {
        print('📱 Offline - deleting marker locally: $markerId');
        await _databaseService.deleteMarker(markerId);
        return true;
      }

      print('🌐 Deleting marker online: $markerId');

      final deleteUrl = '$_baseUrl/markers/$markerId';
      print('📤 DELETE URL: $deleteUrl');

      final response = await _retryOperation(() => http.delete(
            Uri.parse(deleteUrl),
            headers: {
              'Content-Type': 'application/json',
            },
          ));

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Marker deleted online: $markerId');
        await _databaseService.deleteMarker(markerId);
        return true;
      } else {
        print('⚠️ Delete returned ${response.statusCode}');
        print('📄 Response: ${response.body}');
        await _databaseService.deleteMarker(markerId);
        return false;
      }
    } catch (e) {
      print('❌ Error deleting marker: $e');
      await _databaseService.deleteMarker(markerId);
      return false;
    }
  }

  /// GET ALL MARKERS - GET /api/markers
  Future<List<MarkerData>> getMarkers({String? type}) async {
    try {
      final localMarkers = await _databaseService.getAllMarkers();
      print('📖 Loaded ${localMarkers.length} markers from local DB (compact)');

      if (!await _isOnline() || !_backendAvailable) {
        print('📱 Offline/Backend unavailable - using local markers only');
        return localMarkers;
      }

      // ✅ Fetch from server in background (non-blocking)
      Future.microtask(() async {
        try {
          print('🌐 Fetching markers from server...');

          String url = '$_baseUrl/markers';
          if (type != null) {
            url += '?markerType=$type';
          }

          print('📤 GET URL: $url');

          final response = await _retryOperation(() => http.get(
                Uri.parse(url),
                headers: {
                  'Content-Type': 'application/json',
                },
              ));

          print('📥 Response Status: ${response.statusCode}');

          if (response.statusCode == 200) {
            final responseData = jsonDecode(response.body);

            final List<dynamic> markersJson = responseData['data'] ??
                    responseData['items'] ??
                    responseData['markers'] ??
                    responseData is List
                ? responseData
                : [];

            print('✅ Got ${markersJson.length} markers from server');

            for (var markerJson in markersJson) {
              try {
                final marker =
                    MarkerData.fromJson(markerJson as Map<String, dynamic>);
                await _databaseService
                    .insertMarker(marker.copyWith(isSynced: true));
              } catch (e) {
                print('⚠️ Error parsing marker: $e');
              }
            }
          } else {
            print('⚠️ Server returned ${response.statusCode}');
            print('📄 Response: ${response.body}');
          }
        } catch (e) {
          print('⚠️ Background sync error: $e');
        }
      });

      return localMarkers;
    } catch (e) {
      print('❌ Error fetching markers: $e');
      return await _databaseService.getAllMarkers();
    }
  }

  /// GET MARKER BY ID - GET /api/markers/{id}
  Future<MarkerData?> getMarker(String markerId) async {
    try {
      if (!await _isOnline() || !_backendAvailable) {
        return await _databaseService.getMarkerFull(markerId);
      }

      print('🌐 Fetching marker from server: $markerId');

      final url = '$_baseUrl/markers/$markerId';
      print('📤 GET URL: $url');

      final response = await _retryOperation(() => http.get(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
            },
          ));

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final markerJson = responseData['data'] ?? responseData;
        final marker = MarkerData.fromJson(markerJson as Map<String, dynamic>);

        // Save locally
        await _databaseService.insertMarker(marker.copyWith(isSynced: true));

        return marker;
      } else {
        return await _databaseService.getMarkerFull(markerId);
      }
    } catch (e) {
      print('❌ Error fetching marker: $e');
      return await _databaseService.getMarkerFull(markerId);
    }
  }

  /// GET MARKERS BY TYPE - GET /api/markers/type/{type}
  Future<List<MarkerData>> getMarkersByType(String type) async {
    try {
      if (!await _isOnline() || !_backendAvailable) {
        return await _databaseService.getMarkersByType(type);
      }

      print('🌐 Fetching markers by type: $type');

      final url = '$_baseUrl/markers/type/$type';
      print('📤 GET URL: $url');

      final response = await _retryOperation(() => http.get(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
            },
          ));

      print('📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> markersJson = responseData['data'] ?? [];
        return markersJson
            .map((m) => MarkerData.fromJson(m as Map<String, dynamic>))
            .toList();
      } else {
        return await _databaseService.getMarkersByType(type);
      }
    } catch (e) {
      print('❌ Error fetching markers by type: $e');
      return await _databaseService.getMarkersByType(type);
    }
  }

  // ==================== CONNECTIVITY & SYNC ====================

  Future<bool> _isOnline() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      print('❌ Connectivity check error: $e');
      return false;
    }
  }

  Future<void> startAutoSync() async {
    try {
      _connectivity.onConnectivityChanged.listen((result) async {
        if (result != ConnectivityResult.none) {
          print('🌐 Connected! Starting auto-sync...');
          await syncOfflineData();
        } else {
          print('📱 Disconnected - using offline mode');
        }
      });
    } catch (e) {
      print('❌ Error setting up auto-sync: $e');
    }
  }

  /// ✅ RETRY LOGIC with detailed logging
  Future<http.Response> _retryOperation(
    Future<http.Response> Function() operation,
  ) async {
    int attempts = 0;

    while (attempts < MAX_RETRIES) {
      try {
        final response = await operation().timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Request timeout after 30 seconds');
          },
        );
        if (attempts > 0) {
          print('✅ Request succeeded on attempt ${attempts + 1}');
        }
        return response;
      } catch (e) {
        attempts++;
        print('⚠️ Attempt $attempts failed: $e');

        if (attempts >= MAX_RETRIES) {
          print('❌ Max retries ($MAX_RETRIES) reached');
          rethrow;
        }

        print('⏳ Waiting ${RETRY_DELAY.inSeconds}s before retry...');
        await Future.delayed(RETRY_DELAY);
      }
    }

    throw Exception('All retries failed');
  }

  int _generateJobId() {
    return DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }

  /// ✅ UPDATED: Manually sync all pending offline data with FULL marker data
  Future<void> syncOfflineData() async {
    if (_autoSyncRunning) {
      print('⚠️ Sync already running, skipping...');
      return;
    }

    if (!_backendAvailable) {
      print('📱 Backend unavailable - skipping sync');
      return;
    }

    try {
      _autoSyncRunning = true;
      _updateSyncStatus(SyncStatus.syncing);

      // ✅ Step 1: Get unsynced markers (COMPACT version)
      final pendingMarkers = await _databaseService.getUnsyncedMarkers();

      if (pendingMarkers.isEmpty) {
        print('✅ No pending items to sync');
        _updateSyncStatus(SyncStatus.synced);
        _autoSyncRunning = false;
        return;
      }

      print('🔄 Starting sync of ${pendingMarkers.length} markers...');

      // ✅ Step 2: Load FULL marker data for each marker before syncing
      print('📦 Loading full data for ${pendingMarkers.length} markers...');
      final fullMarkers = <MarkerData>[];
      for (var marker in pendingMarkers) {
        try {
          final fullMarker = await _databaseService.getMarkerFull(marker.id);
          if (fullMarker != null) {
            fullMarkers.add(fullMarker);
          }
        } catch (e) {
          print('⚠️ Could not load full data for ${marker.id}: $e');
        }
      }

      print('✅ Loaded full data for ${fullMarkers.length} markers');

      if (fullMarkers.isEmpty) {
        print('⚠️ No markers with full data to sync');
        _updateSyncStatus(SyncStatus.failed);
        _autoSyncRunning = false;
        return;
      }

      // ✅ Step 3: Run isolate with FULL marker data
      final result = await compute(
        _syncMarkersInIsolate,
        {
          'markers': fullMarkers, // Use FULL data, not compact
          'baseUrl': _baseUrl,
          'jobId': _generateJobId()
        },
      );

      final success = result['success'] as int;
      final failed = result['failed'] as int;
      final results = result['results'] as List<dynamic>?;

      print('✅ Isolate returned: $success success, $failed failed');

      // ✅ Step 4: Update database in MAIN THREAD based on results
      if (results != null && results.isNotEmpty) {
        print('🔄 Updating database for synced markers...');

        for (var r in results) {
          final markerId = r['markerId'] as String;
          final status = r['status'] as String;

          if (status == 'success') {
            print('  💾 Marking $markerId as synced');
            await _databaseService.markMarkerAsSynced(markerId, markerId);
            print('  ✅ $markerId is now synced in database');
          } else if (status == 'failed') {
            print('  ❌ $markerId failed (${r['statusCode']}): ${r['error']}');
          } else {
            print('  ⚠️ $markerId error: ${r['error']}');
          }
        }

        print('📊 Sync Results Summary:');
        for (var r in results) {
          final status = r['status'];
          final markerId = r['markerId'];
          if (status == 'success') {
            print('  ✅ $markerId - SYNCED');
          } else if (status == 'failed') {
            print('  ❌ $markerId - FAILED (${r['statusCode']}): ${r['error']}');
          } else {
            print('  ⚠️ $markerId - ERROR: ${r['error']}');
          }
        }
      }

      // ✅ Check pending count AFTER database updates
      final pendingNow = await _databaseService.getSyncQueueCount();
      print('📊 Pending after sync: $pendingNow');

      _updateSyncStatus(failed == 0 ? SyncStatus.synced : SyncStatus.failed);
      _autoSyncRunning = false;
    } catch (e) {
      print('❌ Error during sync: $e');
      print('❌ Stack: ${StackTrace.current}');
      _updateSyncStatus(SyncStatus.failed);
      _autoSyncRunning = false;
    }
  }

  /// ✅ Static function for isolate - runs heavy sync operations with FULL marker data
  static Future<Map<String, dynamic>> _syncMarkersInIsolate(
      Map<String, dynamic> params) async {
    final markers = params['markers'] as List<MarkerData>;
    final baseUrl = params['baseUrl'] as String;
    final jobId = (params['jobId'] as num?)?.toInt() ?? 0;

    print('🔄 [Isolate] Starting sync with JOB ID: $jobId');
    print('🔄 [Isolate] Syncing ${markers.length} markers (FULL DATA)');

    int successCount = 0;
    int failureCount = 0;
    final List<Map<String, dynamic>> syncResults = [];

    for (final marker in markers) {
      try {
        print('🔄 [Isolate] Syncing marker: ${marker.id}');

        // Set JOBID for tracking
        marker.JOBID = jobId;

        // Get full JSON with all data (photos, polylines)
        final markerJson = marker.toJson();
        print(
            '📤 [Isolate] Sending marker with ${marker.photos.length} photos and ${marker.polylinePoints?.length ?? 0} polyline points');

        final response = await http
            .post(
              Uri.parse('$baseUrl/markers'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(markerJson),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 201 || response.statusCode == 200) {
          print('✅ [Isolate] SUCCESS: ${marker.id}');
          successCount++;
          syncResults.add({
            'markerId': marker.id,
            'status': 'success',
            'statusCode': response.statusCode,
          });
        } else {
          print('❌ [Isolate] FAILED: ${marker.id} (${response.statusCode})');
          print('📄 [Isolate] Response: ${response.body}');
          failureCount++;
          syncResults.add({
            'markerId': marker.id,
            'status': 'failed',
            'statusCode': response.statusCode,
            'error': response.body,
          });
        }
      } catch (e) {
        print('❌ [Isolate] ERROR: ${marker.id} - $e');
        failureCount++;
        syncResults.add({
          'markerId': marker.id,
          'status': 'error',
          'error': e.toString(),
        });
      }
    }

    final geometryUrl = '$baseUrl/markers/createGeometry/$jobId';
    final geometryResponse = await http
        .get(Uri.parse(geometryUrl))
        .timeout(const Duration(seconds: 60));

    print(
        '✅ [Isolate] Sync complete: $successCount success, $failureCount failed');

    return {
      'success': successCount,
      'failed': failureCount,
      'results': syncResults,
      'geometryLine': geometryResponse
    };
  }

  void _updateSyncStatus(SyncStatus status) {
    _syncStatus = status;
    _syncStatusController.add(status);
  }

  SyncStatus get syncStatus => _syncStatus;

  Future<bool> hasPendingSync() async {
    final count = await _databaseService.getSyncQueueCount();
    return count > 0;
  }

  Future<int> getPendingSyncCount() async {
    return await _databaseService.getSyncQueueCount();
  }

  void dispose() {
    _syncStatusController.close();
  }
}

// ==================== API REQUEST/RESPONSE MODELS ====================

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String message;
  final int statusCode;

  ApiResponse({
    required this.success,
    this.data,
    required this.message,
    required this.statusCode,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] ?? false,
      data: json['data'],
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
    );
  }
}
