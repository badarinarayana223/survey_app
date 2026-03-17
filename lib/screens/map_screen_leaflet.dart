import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:kptcl_survey/widgets/breaker_attributes_dialog.dart';
import 'package:kptcl_survey/widgets/busbar_attributes_dialog.dart';
import 'package:kptcl_survey/widgets/capacitor_attributes_dialog.dart';
import 'package:kptcl_survey/widgets/ct_attributes_dialog.dart';
import 'package:kptcl_survey/widgets/gos_attributes_dialog.dart';
import 'package:kptcl_survey/widgets/la_attributes_dialog.dart';
import 'package:kptcl_survey/widgets/pt_attributes.dart';
import 'package:kptcl_survey/widgets/transformer_attributes_dialog.dart';
import 'package:latlong2/latlong.dart';
import '../models/marker_data.dart';
import '../models/user_session.dart';
import '../services/location_services.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/picklist_database_service.dart';
import '../services/picklist_service.dart';
import '../widgets/tower_attributes_dialog.dart';
import '../widgets/substation_attributes_dialog.dart';
import 'dart:io';
import '../services/wms_tile_provider.dart';
import '../widgets/line_feature_attributes_dialog.dart';

enum SyncStatus { idle, syncing, synced, failed }

enum MapViewType { normal, satellite }

class MapScreenLeaflet extends StatefulWidget {
  const MapScreenLeaflet({Key? key}) : super(key: key);

  @override
  State<MapScreenLeaflet> createState() => _MapScreenLeafletState();
}

class _MapScreenLeafletState extends State<MapScreenLeaflet> {
  late MapController _mapController;
  final LocationService _locationService = LocationService();
  final DatabaseService _databaseService = DatabaseService();
  final ApiService _apiService = ApiService();
  final Connectivity _connectivity = Connectivity();
  final PickListService _picklistService = PickListService();
  final PickListDatabaseService _picklistDatabaseService =
      PickListDatabaseService();

  List<MarkerData> _markers = [];
  bool _isRepositioningMarker = false;
  String? _currentMarkerType;
  Map<String, String>? _currentAttributes;
  LatLng? _currentUserLocation;
  LatLng? _markerStartLocation;

  // Polygon drawing for substation
  bool _isDrawingPolygon = false;
  List<LatLng> _polygonPoints = [];

  // Karnataka bounds
  static const double karnatakaLatitude = 15.3173;
  static const double karnatakaLongitude = 75.7139;

  // Sync status
  int _pendingSyncCount = 0;
  bool _isOnline = true;
  String _syncStatus = 'Idle';
  DateTime? _lastSyncTime;

  // Buffer distance in meters (500 meters for repositioning)
  static const double BUFFER_RADIUS_METERS = 500.0;

  // Map view type
  MapViewType _currentMapView = MapViewType.normal;

  // ✅ NEW: Loading indicators
  bool _isLoadingMarkers = true;
  bool _isInitializing = true;
  bool _isFirstMarkerLoad = true;

  static const String WMS_URL_TOWER =
      'http://in-h-kptcmapp/api/v1/geoservices/wms/KPTCL_TENANT/tower';
  static const String WMS_LAYER_TOWER = 'tower';

  static const String WMS_URL_SUBSTATION =
      'http://in-h-kptcmapp/api/v1/geoservices/wms/KPTCL_TENANT/mob_substation';
  static const String WMS_LAYER_SUBSTATION = 'MOB_SUBSTATION'; // ✅ CHANGED

  bool _isLoadingWMS = false;
  String? _wmsError;

  bool _showTowerWMS = true;
  bool _showSubstationWMS = true;

  // ✅ NEW: Feature types list
  static const List<String> OFFLINE_LIMITED_FEATURES = ['Tower', 'Substation'];
  // ✅ NEW: Line features that should be drawn as polylines instead of points
  static const List<String> LINE_FEATURES = ['Line_Internal', 'BusBar'];
  static const List<String> UNLIMITED_FEATURES = [
    'Breaker',
    'Transformer(ICT)',
    'GOS',
    //'Reactor',
    'CT',
    // 'BusCoupler',
    'PT',
    'LA',
    // 'WaveTrap',
    'Capacitor_Bank'
  ];

  // ✅ NEW: Feature icons and colors
  static const Map<String, IconData> FEATURE_ICONS = {
    'Tower': Icons.electric_bolt,
    'Substation': Icons.electrical_services,
    'Breaker': Icons.power_settings_new,
    'Transformer(ICT)': Icons.transform,
    'BusBar': Icons.cable,
    'Line_Internal': Icons.cable,
    'GOS': Icons.circle,
    'Reactor': Icons.radio_button_checked,
    'CT': Icons.grain,
    'BusCoupler': Icons.link,
    'PT': Icons.precision_manufacturing,
    'LA': Icons.flash_on,
    'WaveTrap': Icons.waves,
    'Capacitor_Bank': Icons.battery_charging_full,
  };

  static const Map<String, Color> FEATURE_COLORS = {
    'Tower': Colors.red,
    'Substation': Colors.orange,
    'Breaker': Colors.blue,
    'Transformer(ICT)': Colors.purple,
    'BusBar': Colors.teal,
    'Line_Internal': Colors.cyan,
    'GOS': Colors.indigo,
    'Reactor': Colors.pink,
    'CT': Colors.amber,
    'BusCoupler': Colors.green,
    'PT': Colors.blueGrey,
    'LA': Colors.deepPurple,
    'WaveTrap': Colors.lightBlue,
    'Capacitor_Bank': Colors.lime,
  };

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    // Get all user roles
    if (kDebugMode) {
      print('User roles: ${UserSession.instance.roles}');
    }
// Get username
    if (kDebugMode) {
      print('Username: ${UserSession.instance.username}');
    }

    _checkBackendAndInitialize();
  }

  Future<void> _checkBackendAndInitialize() async {
    try {
      if (kDebugMode) {
        print('⏳ Checking backend availability...');
      }

      // This should NOT throw - it handles errors internally
      await _apiService.checkBackendAvailability();

      // Only update UI if widget is still mounted
      if (!mounted) return;

      if (_apiService.isBackendAvailable) {
        if (kDebugMode) {
          print('✅ Backend available - Manual sync enabled');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Backend connected - Manual sync available'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        if (kDebugMode) {
          print('📱 Backend not available - Offline mode active');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '📱 Backend unavailable\nWorking in offline mode\nAll data saved locally for later sync',
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
          ),
        );
      }

      // Continue with app initialization
      await _initializeApp();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Initialization error: $e');
      }

      // Only try to show error if mounted
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Initialization error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }

      // Still initialize app in offline mode
      try {
        await _initializeApp();
      } catch (initError) {
        if (kDebugMode) {
          print('❌ App initialization failed: $initError');
        }
      }
    }
  }

  // ✅ NEW: Test both WMS services
  Future<void> _testWMSAvailability() async {
    try {
      if (kDebugMode) {
        print('🌍 Testing WMS services...');
      }
      setState(() => _isLoadingWMS = true);

      // Test Tower WMS
      final towerUri =
          Uri.parse('$WMS_URL_TOWER?request=GetCapabilities&service=WMS');
      final substationUri =
          Uri.parse('$WMS_URL_SUBSTATION?request=GetCapabilities&service=WMS');

      final client = HttpClient();

      try {
        final towerRequest =
            await client.getUrl(towerUri).timeout(const Duration(seconds: 5));
        final towerResponse = await towerRequest.close();
        if (towerResponse.statusCode == 200) {
          if (kDebugMode) {
            print('✅ Tower WMS available');
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Tower WMS unavailable: $e');
        }
      }

      try {
        final substationRequest = await client
            .getUrl(substationUri)
            .timeout(const Duration(seconds: 5));
        final substationResponse = await substationRequest.close();
        if (substationResponse.statusCode == 200) {
          if (kDebugMode) {
            print('✅ Substation WMS available');
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Substation WMS unavailable: $e');
        }
      }

      setState(() => _isLoadingWMS = false);
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ WMS test error: $e');
      }
      if (mounted) {
        setState(() => _isLoadingWMS = false);
      }
    }
  }

  // ✅ NEW: Build WMS TileLayer
  // ✅ FIXED: Build WMS TileLayer with proper bbox calculation
  // ✅ SIMPLEST FIX: Use real WMS endpoint without placeholders
  TileLayer _buildWMSLayer() {
    return TileLayer(
      // Use the actual WMS service - it will accept standard z/x/y conversion
      urlTemplate: 'http://localhost/api/v1/geoservices/wms/NewTenant/tower'
          '?service=WMS'
          '&version=1.3.0'
          '&request=GetMap'
          '&layers=MOB_TOWER'
          '&styles='
          '&width=256'
          '&height=256'
          '&crs=EPSG:3857'
          '&format=image/png&transparent=true'
          '&bbox={minX},{minY},{maxX},{maxY}', // ✅ Keep this for WMS
      additionalOptions: const {
        'crs': 'EPSG:3857',
        'format': 'image/png',
      },
      userAgentPackageName: 'com.example.kptcl_survey',
    );
  }

  Future<void> _initializeApp() async {
    try {
      if (kDebugMode) {
        print('🚀 Starting app initialization...');
      }

      final futures = <Future<void>>[
        _loadMarkersOptimized(),
        _monitorConnectivity(),
        _startLocationTracking(),
        _testWMSAvailability(),
      ];

      await Future.wait<void>(futures, eagerError: false).catchError((e) {
        if (kDebugMode) {
          print('⚠️ Some initialization tasks failed (continuing): $e');
        }
      });

      _monitorSyncStatus();
      _setupLocationStream();

      if (mounted) {
        setState(() => _isInitializing = false);
        if (kDebugMode) {
          print('✅ Initialization complete!');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Initialization error: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Initialization error: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isInitializing = false);
      }
    }
  }

  Future<void> _loadMarkersOptimized() async {
    try {
      if (!mounted) return;
      // ✅ Only show full-screen spinner on very first load
      if (_isFirstMarkerLoad) {
        setState(() => _isLoadingMarkers = true);
      }

      if (kDebugMode) {
        print('📖 Loading markers...');
      }
      final markers = await _databaseService.getAllMarkers();

      if (mounted) {
        setState(() {
          _markers = markers;
          _isLoadingMarkers = false;
          _isFirstMarkerLoad = false; // ✅ Never show spinner again
        });
      }

      if (kDebugMode) {
        print('✅ Loaded ${markers.length} markers');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error loading markers: $e');
      }
      if (mounted) {
        setState(() {
          _isLoadingMarkers = false;
          _isFirstMarkerLoad = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading markers: $e')),
        );
      }
    }
  }

  void _setupLocationStream() {
    try {
      _locationService.getLocationUpdates().listen((location) {
        if (mounted) {
          setState(() => _currentUserLocation = location);
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Location stream setup failed: $e');
      }
      _startLocationTrackingPolling();
    }
  }

  Future<void> _startLocationTrackingPolling() async {
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        _startLocationTracking();
        _startLocationTrackingPolling();
      }
    });
  }

  Future<void> _monitorConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      if (mounted) {
        setState(() => _isOnline = result != ConnectivityResult.none);
      }

      _connectivity.onConnectivityChanged.listen((result) {
        if (mounted) {
          setState(() => _isOnline = result != ConnectivityResult.none);
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('❌ Connectivity error: $e');
      }
    }
  }

  Future<void> _startLocationTracking() async {
    try {
      final location = await _locationService.getCurrentLocation();
      if (location != null && mounted) {
        setState(() => _currentUserLocation = location);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting location: $e');
      }
    }
  }

  void _monitorSyncStatus() {
    _apiService.syncStatusStream.listen((status) {
      if (!mounted) return;

      setState(() {
        if (status == SyncStatus.syncing) {
          _syncStatus = 'Syncing...';
        } else if (status == SyncStatus.synced) {
          _syncStatus = 'Synced';
          _lastSyncTime = DateTime.now();

          Future.microtask(() {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ All data synced successfully'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            }
          });
        } else if (status == SyncStatus.failed) {
          _syncStatus = 'Sync Failed';
        } else {
          _syncStatus = 'Idle';
        }
      });
    });

    Future.microtask(() => _updatePendingSyncCount());
  }

  Future<void> _updatePendingSyncCount() async {
    if (!mounted) return;
    if (kDebugMode) {
      print('Checking pending sync count...');
    }
    final count = await _databaseService.getSyncQueueCount();
    if (mounted) {
      setState(() {
        _pendingSyncCount = count;
      });
    }
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371000;
    final lat1 = _degreesToRadians(point1.latitude);
    final lon1 = _degreesToRadians(point1.longitude);
    final lat2 = _degreesToRadians(point2.latitude);
    final lon2 = _degreesToRadians(point2.longitude);

    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;

    final a = (sin(dLat / 2) * sin(dLat / 2)) +
        cos(lat1) * cos(lat2) * (sin(dLon / 2) * sin(dLon / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * 3.14159265359 / 180;
  }

  /// ✅ NEW: Check offline limits before adding marker
  Future<bool> _checkOfflineLimits(String markerType) async {
    try {
      final allMarkers = await _databaseService.getAllMarkers();

      final towerCount =
          allMarkers.where((m) => m.type == 'Tower' && !m.isSynced).length;
      final substationCount =
          allMarkers.where((m) => m.type == 'Substation' && !m.isSynced).length;

      if (markerType == 'Tower') {
        if (towerCount >= 10) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    '❌ Maximum 10 towers allowed in offline mode\n⏳ Please sync to add more'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
          }
          return false;
        }
      } else if (markerType == 'Substation') {
        if (substationCount >= 1) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    '❌ Maximum 1 substation allowed in offline mode\n⏳ Please sync before adding another'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
          }
          return false;
        }
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error checking limits: $e');
      }
      return true;
    }
  }

  Future<void> _addMarker(String markerType) async {
    try {
      // ✅ Check offline limits for Tower and Substation
      if (OFFLINE_LIMITED_FEATURES.contains(markerType)) {
        final canAdd = await _checkOfflineLimits(markerType);
        if (!canAdd) return;
      }

      final location = await _locationService.getCurrentLocation();
      if (location == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Unable to get current location'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // ✅ MODIFIED: Line features now trigger polygon drawing mode
      if (markerType == 'Substation' || LINE_FEATURES.contains(markerType)) {
        setState(() {
          _isDrawingPolygon = true;
          _polygonPoints = [];
          _currentMarkerType = markerType;
          _currentAttributes = {};
          _markerStartLocation = location;
          _currentUserLocation = location;
        });

        _mapController.move(location, 16);

        String instruction = '';
        if (markerType == 'Substation') {
          instruction = '🔲 Tap to draw Substation boundary, then tap ✓';
        } else if (markerType == 'Line_Internal') {
          instruction =
              '📍 Tap to draw Line_Internal route, then tap ✓ (Don\'t close)';
        } else if (markerType == 'BusBar') {
          instruction =
              '📍 Tap start point, then end point of BusBar, then tap ✓';
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(instruction),
              backgroundColor: Colors.blue,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      } else {
        setState(() {
          _isRepositioningMarker = true;
          _currentMarkerType = markerType;
          _currentUserLocation = location;
          _markerStartLocation = location;
          _currentAttributes = {};
        });

        _mapController.move(location, 16);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '📍 Move within ${BUFFER_RADIUS_METERS.toInt()}m to adjust position, then tap ✓',
              ),
              backgroundColor: Colors.blue,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error adding marker: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _confirmMarkerPosition() async {
    if (_currentUserLocation == null || _currentMarkerType == null) {
      return;
    }

    try {
      setState(() => _isRepositioningMarker = false);

      final markerData = MarkerData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _currentMarkerType!,
        latitude: _currentUserLocation!.latitude,
        longitude: _currentUserLocation!.longitude,
        attributes: _currentAttributes ?? {},
        photos: [],
        timestamp: DateTime.now(),
        isSynced: false,
      );

      Future.microtask(() async {
        try {
          await _databaseService.insertMarker(markerData);
          await _loadMarkersOptimized();
          await _updatePendingSyncCount();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    '✅ ${markerData.type} saved locally\n⏳ Click sync to upload'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          if (kDebugMode) {
            print('❌ Error saving marker: $e');
          }
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      });

      setState(() {
        _currentMarkerType = null;
        _markerStartLocation = null;
      });
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error confirming position: $e');
      }
    }
  }

  Future<void> _confirmPolygon() async {
    if (_polygonPoints.isEmpty || _currentMarkerType == null) {
      return;
    }

    try {
      setState(() => _isDrawingPolygon = false);

      final markerData = MarkerData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _currentMarkerType!,
        latitude: _polygonPoints.first.latitude,
        longitude: _polygonPoints.first.longitude,
        attributes: _currentAttributes ?? {},
        polylinePoints: _polygonPoints,
        photos: [],
        timestamp: DateTime.now(),
        isSynced: false,
      );

      Future.microtask(() async {
        try {
          await _databaseService.insertMarker(markerData);
          await _loadMarkersOptimized();
          await _updatePendingSyncCount();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    '✅ Feature saved locally\n⏳ Click sync to upload'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          if (kDebugMode) {
            print('❌ Error saving feature: $e');
          }
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      });

      setState(() {
        _currentMarkerType = null;
        _polygonPoints = [];
        _currentAttributes = {};
      });
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error confirming polygon: $e');
      }
    }
  }

  Future<void> _removeMarker(String markerId) async {
    try {
      await _databaseService.deleteMarker(markerId);
      await _loadMarkersOptimized();
      await _updatePendingSyncCount();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Marker removed'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error removing marker: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    if (_isDrawingPolygon) {
      if (_markerStartLocation != null) {
        final distance = _calculateDistance(_markerStartLocation!, point);
        if (distance <= BUFFER_RADIUS_METERS) {
          // ✅ FIXED: BusBar should only have 2 points (start and end)
          if (_currentMarkerType == 'BusBar' && _polygonPoints.length >= 2) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    '⚠️ BusBar can only have start and end points. Tap ✓ to confirm.'),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 2),
              ),
            );
            return;
          }

          setState(() => _polygonPoints.add(point));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('⚠️ Must be within ${BUFFER_RADIUS_METERS.toInt()}m'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
      return;
    }

    if (_isRepositioningMarker && _markerStartLocation != null) {
      final distance = _calculateDistance(_markerStartLocation!, point);
      if (distance <= BUFFER_RADIUS_METERS) {
        setState(() => _currentUserLocation = point);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ Must be within ${BUFFER_RADIUS_METERS.toInt()}m'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  List<Marker> _buildMarkers() {
    List<Marker> markerList = [];

    // ✅ Current repositioning marker
    if (_currentUserLocation != null && _isRepositioningMarker) {
      markerList.add(
        Marker(
          point: _currentUserLocation!,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4),
              ],
            ),
            child: const Icon(Icons.location_on, color: Colors.white, size: 16),
          ),
        ),
      );
    }

    // ✅ NEW: Preview points while drawing polylines
    if (_isDrawingPolygon && _polygonPoints.isNotEmpty) {
      // Show all points that have been clicked
      for (int i = 0; i < _polygonPoints.length; i++) {
        final point = _polygonPoints[i];
        Color pointColor = Colors.orange;

        if (_currentMarkerType == 'Line_Internal') {
          pointColor = Colors.cyan;
        } else if (_currentMarkerType == 'BusBar') {
          pointColor = Colors.teal;
        }

        markerList.add(
          Marker(
            point: point,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pointColor,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 3),
                ],
              ),
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    // ✅ ALL MARKERS (Point features)
    markerList.addAll(
      _markers
          .where((marker) =>
              !LINE_FEATURES.contains(marker.type)) // Exclude line features
          .map((markerData) {
        Color color = FEATURE_COLORS[markerData.type] ?? Colors.grey;
        IconData icon = FEATURE_ICONS[markerData.type] ?? Icons.location_on;

        if (!markerData.isSynced) {
          color = color.withOpacity(0.6);
        }

        return Marker(
          point: LatLng(markerData.latitude, markerData.longitude),
          child: GestureDetector(
            onTap: () => _showMarkerAttributes(markerData),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                if (!markerData.isSynced)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.yellow[700],
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );

    // ✅ NEW: Add start point markers for LINE FEATURES
    markerList.addAll(
      _markers
          .where((marker) =>
              LINE_FEATURES.contains(marker.type) &&
              marker.polylinePoints != null &&
              marker.polylinePoints!.isNotEmpty)
          .map((markerData) {
        // Get the start point of the polyline
        final startPoint = markerData.polylinePoints!.first;

        // Determine color and icon based on feature type
        Color color = Colors.grey;
        IconData icon = Icons.route;

        if (markerData.type == 'Line_Internal') {
          color = Colors.cyan;
          icon = Icons.cable;
        } else if (markerData.type == 'BusBar') {
          color = Colors.teal;
          icon = Icons.cable;
        } else if (markerData.type == 'Substation') {
          color = Colors.orange;
          icon = Icons.electrical_services;
        }

        if (!markerData.isSynced) {
          color = color.withOpacity(0.6);
        }

        return Marker(
          point: startPoint,
          child: GestureDetector(
            onTap: () => _showMarkerAttributes(markerData),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                if (!markerData.isSynced)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.yellow[700],
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );

    return markerList;
  }

  List<Polyline> _buildPolylines() {
    List<Polyline> polylines = [];

    for (var marker in _markers) {
      if (marker.type == 'Substation' && marker.polylinePoints != null) {
        polylines.add(
          Polyline(
            points: marker.polylinePoints!,
            color: Colors.orange,
            strokeWidth: 3,
            isDotted: false,
          ),
        );
      }
      // ✅ FIXED: Handle Line_Internal and BusBar as polylines
      else if (marker.type == 'Line_Internal' &&
          marker.polylinePoints != null) {
        polylines.add(
          Polyline(
            points: marker.polylinePoints!,
            color: Colors.cyan,
            strokeWidth: 2,
            isDotted: true,
          ),
        );
      } else if (marker.type == 'BusBar' && marker.polylinePoints != null) {
        // ✅ BusBar is a single line between 2 points
        polylines.add(
          Polyline(
            points: marker.polylinePoints!,
            color: Colors.teal,
            strokeWidth: 3,
            isDotted: false,
          ),
        );
      }
    }

    // ✅ NEW: Show preview while drawing
    if (_isDrawingPolygon && _polygonPoints.isNotEmpty) {
      Color previewColor = Colors.orange; // Default for Substation
      if (_currentMarkerType == 'Line_Internal') {
        previewColor = Colors.cyan;
      } else if (_currentMarkerType == 'BusBar') {
        previewColor = Colors.teal;
      }

      // ✅ Show line/polyline preview
      polylines.add(
        Polyline(
          points: _polygonPoints,
          color: previewColor,
          strokeWidth: _currentMarkerType == 'BusBar' ? 3 : 2,
          isDotted: _currentMarkerType == 'Line_Internal' ? true : false,
        ),
      );
    }

    return polylines;
  }

  List<Widget> _buildMapLayers() {
    return [
      // BASE LAYER (Normal or Satellite)
      if (_currentMapView == MapViewType.normal)
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.kptcl_survey',
        )
      else
        TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.example.kptcl_survey',
        ),

      // ✅ TOWER WMS LAYER (Conditional)
      if (_showTowerWMS)
        TileLayer(
          tileProvider: WMSTileProvider(
            baseUrl: WMS_URL_TOWER,
            layer: WMS_LAYER_TOWER,
            version: '1.3.0',
            crs: 'EPSG:3857',
          ),
        ),

      // ✅ SUBSTATION WMS LAYER (Conditional)
      if (_showSubstationWMS)
        TileLayer(
          tileProvider: WMSTileProvider(
            baseUrl: WMS_URL_SUBSTATION,
            layer: WMS_LAYER_SUBSTATION,
            version: '1.3.0',
            crs: 'EPSG:3857',
            style: 'Default', // ✅ ADD THIS
          ),
        ),

      // MARKERS AND POLYLINES (on top)
      MarkerLayer(markers: _buildMarkers()),
      PolylineLayer(polylines: _buildPolylines()),
    ];
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _showMarkerAttributes(MarkerData markerData) {
    if (markerData.type == 'Tower') {
      showDialog(
        context: context,
        builder: (context) => TowerAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'Substation') {
      showDialog(
        context: context,
        builder: (context) => SubstationAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'Breaker') {
      showDialog(
        context: context,
        builder: (context) => BreakerAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'Transformer(ICT)') {
      showDialog(
        context: context,
        builder: (context) => TransformerAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'GOS') {
      showDialog(
        context: context,
        builder: (context) => GOSAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'CT') {
      showDialog(
        context: context,
        builder: (context) => CTAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'PT') {
      showDialog(
        context: context,
        builder: (context) => PTAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'LA') {
      showDialog(
        context: context,
        builder: (context) => LAAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'Capacitor_Bank') {
      showDialog(
        context: context,
        builder: (context) => CapacitorBankAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'BusBar') {
      showDialog(
        context: context,
        builder: (context) => BusBarAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else if (markerData.type == 'Line_Internal') {
      // ✅ NEW: Attributes dialog for line features
      showDialog(
        context: context,
        builder: (context) => LineFeatureAttributesDialog(
          markerData: markerData,
          onMarkerUpdated: () {
            _loadMarkersOptimized();
            _updatePendingSyncCount();
          },
          onRemove: () {
            _removeMarker(markerData.id);
          },
        ),
      );
    } else {
      // ✅ Generic dialog for other features
      // showDialog(
      //   context: context,
      //   builder: (context) => AlertDialog(
      //     title: Text('${markerData.type} Details'),
      //     content: Column(
      //       mainAxisSize: MainAxisSize.min,
      //       crossAxisAlignment: CrossAxisAlignment.start,
      //       children: [
      //         Text('ID: ${markerData.id}'),
      //         const SizedBox(height: 8),
      //         Text('Latitude: ${markerData.latitude.toStringAsFixed(6)}'),
      //         const SizedBox(height: 8),
      //         Text('Longitude: ${markerData.longitude.toStringAsFixed(6)}'),
      //         const SizedBox(height: 12),
      //         if (markerData.polylinePoints != null &&
      //             markerData.polylinePoints!.isNotEmpty)
      //           Column(
      //             crossAxisAlignment: CrossAxisAlignment.start,
      //             children: [
      //               Text(
      //                 'Route: ${markerData.polylinePoints!.length} points',
      //                 style: const TextStyle(fontWeight: FontWeight.bold),
      //               ),
      //               const SizedBox(height: 8),
      //               Text(
      //                 'Start: ${markerData.polylinePoints!.first.latitude.toStringAsFixed(6)}, ${markerData.polylinePoints!.first.longitude.toStringAsFixed(6)}',
      //                 style: const TextStyle(fontSize: 12),
      //               ),
      //               Text(
      //                 'End: ${markerData.polylinePoints!.last.latitude.toStringAsFixed(6)}, ${markerData.polylinePoints!.last.longitude.toStringAsFixed(6)}',
      //                 style: const TextStyle(fontSize: 12),
      //               ),
      //               const SizedBox(height: 12),
      //             ],
      //           ),
      //         if (markerData.attributes.isNotEmpty) ...[
      //           const Text('Attributes:', style: TextStyle(fontWeight: FontWeight.bold)),
      //           ...markerData.attributes.entries.map((e) =>
      //               Text('${e.key}: ${e.value}'))
      //         ]
      //       ],
      //     ),
      //     actions: [
      //       TextButton(
      //         onPressed: () => Navigator.pop(context),
      //         child: const Text('Close'),
      //       ),
      //       ElevatedButton(
      //         style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
      //         onPressed: () {
      //           Navigator.pop(context);
      //           _removeMarker(markerData.id);
      //         },
      //         child: const Text('Delete', style: TextStyle(color: Colors.white)),
      //       ),
      //     ],
      //   ),
      // );
    }
  }

  /// ✅ MODIFIED: Manual sync - Clear offline data after successful sync
  Future<void> _manualSync() async {
    if (!_isOnline) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                '📱 Mobile is offline - Cannot sync\nPlease connect to internet'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    if (!_apiService.isBackendAvailable) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                '🔴 Backend server unavailable - Cannot sync\nPlease try again later'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    final pendingMarkers = await _databaseService.getAllMarkers();
    final emptyMarkers = pendingMarkers
        .where((m) =>
            !m.isSynced &&
            (m.attributes == null ||
                m.attributes!.isEmpty ||
                m.attributes!.values
                    .every((v) => v == null || v.toString().trim().isEmpty)))
        .toList();

    if (emptyMarkers.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ ${emptyMarkers.length} record(s) have no attributes filled.\n'
              'Please fill at least one field before syncing.\n'
              'Types: ${emptyMarkers.map((m) => m.type).toSet().join(', ')}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⏳ Syncing data...'),
          backgroundColor: Colors.blue,
        ),
      );
    }

    try {
      await _apiService.syncOfflineData();

      // ✅ NEW: After successful sync, delete all offline data
      if (kDebugMode) {
        print('🗑️ Deleting synced offline data...');
      }
      final allMarkers = await _databaseService.getAllMarkers();
      for (var marker in allMarkers) {
        if (marker.isSynced) {
          await _databaseService.deleteMarker(marker.id);
        }
      }

      await _loadMarkersOptimized();
      await _updatePendingSyncCount();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Sync successful! Offline data cleared'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sync error: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Sync failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<int> _getPickListCount() async {
    return await _picklistDatabaseService.getPickListCount();
  }

  Future<void> _syncPickListData() async {
    if (!_isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📱 Mobile is offline - Cannot sync picklists'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (!_apiService.isBackendAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔴 Backend server unavailable'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Show loading dialog
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        title: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Syncing PickList Data'),
          ],
        ),
        content: Text(
            'Fetching picklist values from server...\nThis may take a moment.'),
      ),
    );

    try {
      final success = await _picklistService.syncPickLists();

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? '✅ PickList data synced successfully\n💾 ${await _getPickListCount()} items stored offline'
                  : '❌ PickList sync failed - Using existing data',
            ),
            backgroundColor: success ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sync error: $e');
      }
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KPTCL - Survey'),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Tooltip(
              message: _apiService.isBackendAvailable
                  ? 'Backend: Connected ✅'
                  : 'Backend: Offline 📱',
              child: Icon(
                _apiService.isBackendAvailable
                    ? Icons.cloud_done
                    : Icons.cloud_off,
                color: _apiService.isBackendAvailable
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
          ),
          // ✅ NEW: WMS Layer Toggles
          // ✅ Tower WMS Toggle
          Tooltip(
            message: 'Toggle Tower WMS',
            child: IconButton(
              icon: Icon(
                _showTowerWMS ? Icons.layers : Icons.layers_clear,
                color: _showTowerWMS ? Colors.blue : Colors.grey,
              ),
              onPressed: () {
                setState(() => _showTowerWMS = !_showTowerWMS);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Tower WMS: ${_showTowerWMS ? 'Visible ✅' : 'Hidden ❌'}'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
          Tooltip(
            message: 'Toggle Substation WMS',
            child: IconButton(
              icon: Icon(
                _showSubstationWMS
                    ? Icons.electrical_services
                    : Icons.hide_source,
                color: _showSubstationWMS ? Colors.orange : Colors.grey,
              ),
              onPressed: () {
                setState(() => _showSubstationWMS = !_showSubstationWMS);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(_showSubstationWMS
                        ? '🟠 Substation WMS: ON'
                        : '🔴 Substation WMS: OFF'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),

          PopupMenuButton(
            onSelected: (value) {
              setState(() {
                _currentMapView = value;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: MapViewType.normal,
                child: Row(
                  children: [
                    Icon(Icons.map,
                        color: _currentMapView == MapViewType.normal
                            ? Colors.blue
                            : Colors.grey),
                    const SizedBox(width: 10),
                    const Text('Normal View'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: MapViewType.satellite,
                child: Row(
                  children: [
                    Icon(Icons.satellite,
                        color: _currentMapView == MapViewType.satellite
                            ? Colors.blue
                            : Colors.grey),
                    const SizedBox(width: 10),
                    const Text('Satellite View'),
                  ],
                ),
              ),
            ],
          ),
          if (_pendingSyncCount > 0)
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: _manualSync,
                child: Badge(
                  label: Text(_pendingSyncCount.toString()),
                  child: const Tooltip(
                    message: 'Tap to sync data',
                    child: Icon(Icons.cloud_upload),
                  ),
                ),
              ),
            ),
          // ✅ NEW: Sync PickList data button
          Tooltip(
            message: 'Sync PickList Data',
            child: IconButton(
              icon: const Icon(Icons.download_for_offline),
              color: Colors.blue,
              onPressed: _syncPickListData,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_isLoadingMarkers)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading markers...'),
                ],
              ),
            )
          else
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                center: const LatLng(karnatakaLatitude, karnatakaLongitude),
                zoom: 8,
                onTap: _onMapTap,
              ),
              children: _buildMapLayers(),
            ),

          // Zoom controls
          Positioned(
            right: 16,
            bottom: 100,
            child: Column(
              children: [
                FloatingActionButton(
                  mini: true,
                  onPressed: () {
                    _mapController.move(
                      _mapController.center,
                      _mapController.zoom + 1,
                    );
                  },
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.add, color: Colors.black),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  mini: true,
                  onPressed: () {
                    _mapController.move(
                      _mapController.center,
                      _mapController.zoom - 1,
                    );
                  },
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.remove, color: Colors.black),
                ),
              ],
            ),
          ),

          if (_isRepositioningMarker)
            Positioned(
              right: 16,
              bottom: 250,
              child: FloatingActionButton(
                onPressed: _confirmMarkerPosition,
                backgroundColor: Colors.green,
                child: const Icon(Icons.check),
              ),
            ),

          if (_isDrawingPolygon)
            Positioned(
              right: 16,
              bottom: 250,
              child: FloatingActionButton(
                onPressed: _confirmPolygon,
                backgroundColor: Colors.green,
                child: const Icon(Icons.check),
              ),
            ),

          // Connection status bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: _isOnline ? Colors.green[600] : Colors.red[600],
              child: Row(
                children: [
                  Icon(
                    _isOnline ? Icons.cloud_done : Icons.cloud_off,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isOnline
                        ? '✅ ONLINE - Ready to sync'
                        : '📱 OFFLINE - Data saved locally',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_wmsError != null)
            Positioned(
              top: 50,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _wmsError!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          // Repositioning status
          if (_isRepositioningMarker)
            Positioned(
              top: 50,
              left: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📍 Adding $_currentMarkerType',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Move within ${BUFFER_RADIUS_METERS.toInt()}m',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),

          if (_isDrawingPolygon)
            Positioned(
              top: 50,
              left: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _currentMarkerType == 'Substation'
                      ? Colors.orange
                      : Colors.cyan,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentMarkerType == 'Substation'
                          ? '🔲 Boundary: ${_polygonPoints.length} points'
                          : _currentMarkerType == 'BusBar'
                              ? '📍 BusBar: ${_polygonPoints.length}/2 points'
                              : '📍 Route: ${_polygonPoints.length} points',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap map to add points',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),

          // ✅ MODIFIED: FAB menu with all features
          if (!_isRepositioningMarker && !_isDrawingPolygon)
            Positioned(
              bottom: 80,
              left: 16,
              child: FloatingActionButton(
                heroTag: 'main_fab',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => DraggableScrollableSheet(
                      expand: false,
                      initialChildSize: 0.6,
                      minChildSize: 0.4,
                      maxChildSize: 0.95,
                      builder: (context, scrollController) =>
                          SingleChildScrollView(
                        controller: scrollController,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Limited features with restrictions
                              const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  'Limited Features (Max: 10 Towers, 1 Substation)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                              ListTile(
                                leading: const Icon(Icons.electric_bolt,
                                    color: Colors.red),
                                title: const Text('Tower'),
                                subtitle: const Text('Max 10 offline'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _addMarker('Tower');
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.electrical_services,
                                    color: Colors.orange),
                                title: const Text('Substation'),
                                subtitle:
                                    const Text('Max 1 offline - Draw boundary'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _addMarker('Substation');
                                },
                              ),
                              const Divider(),

                              // ✅ NEW: Line features
                              const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  'Line Features (Draw routes on map)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                              // ListTile(
                              //   leading: const Icon(Icons.cable, color: Colors.cyan),
                              //   title: const Text('Line_Internal'),
                              //   subtitle: const Text('Draw route (no closing)'),
                              //   onTap: () {
                              //     Navigator.pop(context);
                              //     _addMarker('Line_Internal');
                              //   },
                              // ),
                              ListTile(
                                leading:
                                    const Icon(Icons.cable, color: Colors.teal),
                                title: const Text('BusBar'),
                                subtitle: const Text(
                                    'Single line (2 points: start & end)'),
                                onTap: () {
                                  Navigator.pop(context);
                                  _addMarker('BusBar');
                                },
                              ),
                              const Divider(),

                              // Unlimited features
                              const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  'Unlimited Features (Point markers)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                              ...UNLIMITED_FEATURES.map((feature) {
                                return ListTile(
                                  leading: Icon(
                                    FEATURE_ICONS[feature] ?? Icons.location_on,
                                    color:
                                        FEATURE_COLORS[feature] ?? Colors.grey,
                                  ),
                                  title: Text(feature),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _addMarker(feature);
                                  },
                                );
                              }).toList(),
                              const Divider(),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  '💡 Tap marker/line on map to edit or delete',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
                backgroundColor: Colors.blue,
                child: const Icon(Icons.add, size: 30),
              ),
            ),

          // Cancel polygon button
          if (_isDrawingPolygon)
            Positioned(
              bottom: 140,
              left: 16,
              child: FloatingActionButton(
                onPressed: () {
                  setState(() {
                    _isDrawingPolygon = false;
                    _polygonPoints = [];
                    _currentMarkerType = null;
                  });
                },
                backgroundColor: Colors.red,
                mini: true,
                tooltip: 'Cancel',
                child: const Icon(Icons.close),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
