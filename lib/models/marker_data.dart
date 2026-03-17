import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

// ✅ OPTIMIZED FOR SCHEMA NORMALIZATION
// Photos and polylines are stored in separate tables, not in the markers table
class MarkerData {
  final String id;
  final String type;
  final double latitude;
  final double longitude;
  final Map<String, dynamic>? attributes;
  final List<Map<String, dynamic>>
      photos; // ✅ Loaded separately, not stored in DB
  final DateTime timestamp;
  final bool isSynced;
  final String? linkedMarkerId;
  final String? direction;
  final List<LatLng>? polylinePoints; // ✅ Loaded separately, not stored in DB
  final String? syncedAt;
  final String? serverSyncId;
  final String? createdBy;
  final String? markerType;
  final String? markerUuid;
  int? JOBID = 0;

  MarkerData({
    required this.id,
    required this.type,
    required this.latitude,
    required this.longitude,
    this.attributes,
    this.photos = const [], // ✅ Default empty list
    DateTime? timestamp,
    this.isSynced = false,
    this.linkedMarkerId,
    this.direction,
    this.polylinePoints,
    this.syncedAt,
    this.serverSyncId,
    this.createdBy,
    this.markerType,
    this.markerUuid,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Copy with modified fields
  MarkerData copyWith({
    String? id,
    String? type,
    double? latitude,
    double? longitude,
    Map<String, dynamic>? attributes,
    List<Map<String, dynamic>>? photos,
    DateTime? timestamp,
    bool? isSynced,
    String? linkedMarkerId,
    String? direction,
    List<LatLng>? polylinePoints,
    String? syncedAt,
    String? serverSyncId,
    String? createdBy,
    String? markerType,
    String? markerUuid,
  }) {
    return MarkerData(
      id: id ?? this.id,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      attributes: attributes ?? this.attributes,
      photos: photos ?? this.photos,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
      linkedMarkerId: linkedMarkerId ?? this.linkedMarkerId,
      direction: direction ?? this.direction,
      polylinePoints: polylinePoints ?? this.polylinePoints,
      syncedAt: syncedAt ?? this.syncedAt,
      serverSyncId: serverSyncId ?? this.serverSyncId,
      createdBy: createdBy ?? this.createdBy,
      markerType: markerType ?? this.markerType,
      markerUuid: markerUuid ?? this.markerUuid,
    );
  }

  // ==================== API SERIALIZATION ====================
  // These methods are for communicating with the backend
  // They INCLUDE all data (photos, polylines)

  /// Convert to JSON for API calls (FULL DATA - includes photos & polylines)
  Map<String, dynamic> toJson() {
    if (kDebugMode) {
      print('');
    }
    if (kDebugMode) {
      print('📦 Building JSON for marker: $id');
    }

    // ✅ Handle TRANSMISSION_LINES field
    Map<String, dynamic>? cleanAttributes;

    if (attributes != null) {
      cleanAttributes = Map.from(attributes!);

      if (cleanAttributes.containsKey('TRANSMISSION_LINES')) {
        final tlData = cleanAttributes['TRANSMISSION_LINES'];

        if (kDebugMode) {
          print('   TRANSMISSION_LINES raw type: ${tlData.runtimeType}');
        }

        if (tlData is List) {
          if (kDebugMode) {
            print('   ✅ TRANSMISSION_LINES is a List: ${tlData.length} items');
          }
          try {
            cleanAttributes['TRANSMISSION_LINES'] = jsonEncode(tlData);
            if (kDebugMode) {
              print('   ✅ Converted to JSON string for backend');
            }
          } catch (e) {
            if (kDebugMode) {
              print('   ❌ Error converting to string: $e');
            }
            cleanAttributes['TRANSMISSION_LINES'] = '[]';
          }
        } else if (tlData is String) {
          if (kDebugMode) {
            print('   ✅ Already a string');
          }
        } else {
          if (kDebugMode) {
            print('   ⚠️ Unknown type - converting to JSON string');
          }
          cleanAttributes['TRANSMISSION_LINES'] = jsonEncode(tlData ?? []);
        }
      }
    }

    if (kDebugMode) {
      print('');
    }

    return {
      // ✅ Backend field names (must match CreateMarkerRequest exactly)
      'MarkerUuid': markerUuid ?? id,
      'CreatedBy': createdBy ?? 'Mobile App',
      'MarkerType': markerType ?? type,
      'Direction': direction ?? '',
      'LinkedMarkerId': linkedMarkerId ?? '',

      'PolylinePoints': polylinePoints != null
          ? polylinePoints!
              .map((p) => {'latitude': p.latitude, 'longitude': p.longitude})
              .toList()
          : [],

      // ✅ Core fields
      'Latitude': latitude,
      'Longitude': longitude,
      'Attributes': cleanAttributes ?? {},
      'Photos': photos,
      'JOBID': JOBID,

      // Optional: For local use
      'id': id,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  /// Convert from JSON (from API) - creates full object with all data
  factory MarkerData.fromJson(Map<String, dynamic> json) {
    return MarkerData(
      id: json['id'] ?? json['MarkerUuid'] ?? '',
      type: json['type'] ?? json['MarkerType'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      attributes: json['attributes'] as Map<String, dynamic>?,
      photos: _parsePhotos(json['photos']),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      isSynced: json['isSynced'] ?? false,
      linkedMarkerId: json['linkedMarkerId'],
      direction: json['Direction'] ?? json['direction'],
      polylinePoints: _parsePolylinePoints(json['polylinePoints']),
      syncedAt: json['syncedAt'],
      serverSyncId: json['serverSyncId'],
      createdBy: json['CreatedBy'],
      markerType: json['MarkerType'],
      markerUuid: json['MarkerUuid'],
    );
  }

  // ==================== DATABASE SERIALIZATION ====================
  // ⚠️ CRITICAL: These methods are for the NORMALIZED database schema
  // Photos and polylines are stored separately!

  /// Convert to database map (COMPACT - NO photos or polylinePoints)
  /// ✅ This is what goes into the 'markers' table
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'attributes': attributes != null && attributes!.isNotEmpty
          ? jsonEncode(attributes)
          : null,
      // ❌ NOT included: photos (stored in marker_photos table)
      // ❌ NOT included: polylinePoints (stored in marker_polylines table)
      'timestamp': timestamp.toIso8601String(),
      'isSynced': isSynced ? 1 : 0,
      'linkedMarkerId': linkedMarkerId,
      'direction': direction,
      'syncedAt': syncedAt,
      'serverSyncId': serverSyncId,
      // ✅ Metadata only (don't load full data)
      'photoCount': photos.length,
      'polylineLength': polylinePoints?.length ?? 0,
    };
  }

  /// Convert from database map (COMPACT - rebuilds from markers table only)
  /// ✅ Use this to quickly load marker list for display
  factory MarkerData.fromMap(Map<String, dynamic> map) {
    try {
      // ✅ Parse attributes
      Map<String, dynamic>? parsedAttributes;
      if (map['attributes'] != null && map['attributes'].isNotEmpty) {
        try {
          parsedAttributes =
              jsonDecode(map['attributes']) as Map<String, dynamic>;
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ Error parsing attributes JSON: $e');
          }
          parsedAttributes = {};
        }
      }

      return MarkerData(
        id: map['id'] ?? '',
        type: map['type'] ?? '',
        latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
        attributes: parsedAttributes,
        photos: [], // ❌ NOT loaded from markers table
        timestamp: map['timestamp'] != null
            ? DateTime.parse(map['timestamp'])
            : DateTime.now(),
        isSynced: (map['isSynced'] as int?) == 1,
        linkedMarkerId: map['linkedMarkerId'],
        direction: map['direction'],
        polylinePoints: null, // ❌ NOT loaded from markers table
        syncedAt: map['syncedAt'],
        serverSyncId: map['serverSyncId'],
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error parsing MarkerData from map: $e');
      }
      return MarkerData(
        id: map['id'] ?? '',
        type: map['type'] ?? '',
        latitude: 0.0,
        longitude: 0.0,
      );
    }
  }

  // ==================== METHODS FOR SEPARATE TABLES ====================

  /// ✅ NEW: Get photos for database storage (marker_photos table)
  /// Each photo is stored as a separate row
  List<Map<String, dynamic>> getPhotosForDatabase() {
    final result = <Map<String, dynamic>>[];
    for (int i = 0; i < photos.length; i++) {
      result.add({
        'id': '${id}_photo_$i',
        'markerId': id,
        'photoData': jsonEncode(photos[i]), // Store as JSON
        'sequence': i,
        'createdAt': timestamp.toIso8601String(),
      });
    }
    return result;
  }

  /// ✅ NEW: Get polylines for database storage (marker_polylines table)
  /// Polylines are stored as a single JSON row per marker
  Map<String, dynamic>? getPolylineForDatabase() {
    if (polylinePoints == null || polylinePoints!.isEmpty) return null;

    return {
      'id': '${id}_polyline',
      'markerId': id,
      'polylinePoints': jsonEncode(
        polylinePoints!
            .map((p) => {'latitude': p.latitude, 'longitude': p.longitude})
            .toList(),
      ),
    };
  }

  /// ✅ NEW: Set photos from database (after loading from marker_photos table)
  MarkerData withPhotos(List<Map<String, dynamic>> dbPhotos) {
    final parsedPhotos = <Map<String, dynamic>>[];

    for (var photoRow in dbPhotos) {
      try {
        final photoData = photoRow['photoData'];
        if (photoData is String) {
          parsedPhotos.add(jsonDecode(photoData) as Map<String, dynamic>);
        } else if (photoData is Map<String, dynamic>) {
          parsedPhotos.add(photoData);
        }
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Error parsing photo: $e');
        }
      }
    }

    return copyWith(photos: parsedPhotos);
  }

  /// ✅ NEW: Set polylines from database (after loading from marker_polylines table)
  MarkerData withPolylines(String? dbPolylineJson) {
    if (dbPolylineJson == null) return copyWith(polylinePoints: null);

    try {
      final decoded = jsonDecode(dbPolylineJson) as List;
      final points = decoded.map((p) {
        final lat = (p['latitude'] as num?)?.toDouble() ?? 0.0;
        final lng = (p['longitude'] as num?)?.toDouble() ?? 0.0;
        return LatLng(lat, lng);
      }).toList();

      return copyWith(polylinePoints: points);
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Error parsing polyline from DB: $e');
      }
      return copyWith(polylinePoints: null);
    }
  }

  // ==================== HELPER METHODS ====================

  /// Parse photos from JSON
  static List<Map<String, dynamic>> _parsePhotos(dynamic photosData) {
    if (photosData == null) return [];

    try {
      if (photosData is List) {
        return photosData.whereType<Map<String, dynamic>>().toList();
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Error parsing photos: $e');
      }
    }
    return [];
  }

  /// Parse polyline points from JSON
  static List<LatLng>? _parsePolylinePoints(dynamic points) {
    if (points == null) return null;

    try {
      if (points is List) {
        return points.map((p) {
          if (p is Map<String, dynamic>) {
            final lat = (p['latitude'] as num?)?.toDouble() ?? 0.0;
            final lng = (p['longitude'] as num?)?.toDouble() ?? 0.0;
            return LatLng(lat, lng);
          }
          return const LatLng(0, 0);
        }).toList();
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Error parsing polyline points: $e');
      }
    }
    return null;
  }

  @override
  String toString() {
    return 'MarkerData(id: $id, type: $type, lat: $latitude, lng: $longitude, photos: ${photos.length}, polylines: ${polylinePoints?.length ?? 0}, synced: $isSynced)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarkerData &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          type == other.type &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode =>
      id.hashCode ^ type.hashCode ^ latitude.hashCode ^ longitude.hashCode;
}

// ==================== ATTRIBUTE MODELS ====================

/// TOWER ATTRIBUTES MODEL
class TowerAttributes {
  final String towerId;
  final String heightM;
  final String capacityMW;
  final String voltageLevelKV;
  final String installationDate;
  final String maintenanceStatus;
  final String condition;
  final String lastInspection;
  final String ownerOperator;
  final String contactInfo;

  TowerAttributes({
    required this.towerId,
    required this.heightM,
    required this.capacityMW,
    required this.voltageLevelKV,
    required this.installationDate,
    required this.maintenanceStatus,
    required this.condition,
    required this.lastInspection,
    required this.ownerOperator,
    required this.contactInfo,
  });

  Map<String, String> toMap() {
    return {
      'Tower ID': towerId,
      'Height (m)': heightM,
      'Capacity (MW)': capacityMW,
      'Voltage Level (kV)': voltageLevelKV,
      'Installation Date': installationDate,
      'Maintenance Status': maintenanceStatus,
      'Condition': condition,
      'Last Inspection': lastInspection,
      'Owner/Operator': ownerOperator,
      'Contact Info': contactInfo,
    };
  }

  static List<String> getAttributesList() {
    return [
      'Tower ID',
      'Height (m)',
      'Capacity (MW)',
      'Voltage Level (kV)',
      'Installation Date',
      'Maintenance Status',
      'Condition',
      'Last Inspection',
      'Owner/Operator',
      'Contact Info',
    ];
  }

  static bool validateAttributes(Map<String, String> attrs) {
    final requiredKeys = getAttributesList();
    return requiredKeys.every((key) => attrs[key]?.isNotEmpty ?? false);
  }
}

/// SUBSTATION ATTRIBUTES MODEL
class SubstationAttributes {
  final String substationId;
  final String capacityMVA;
  final String voltageLevelsKV;
  final String status;
  final String installationDate;
  final String transformersCount;
  final String lastInspection;
  final String operatorName;

  SubstationAttributes({
    required this.substationId,
    required this.capacityMVA,
    required this.voltageLevelsKV,
    required this.status,
    required this.installationDate,
    required this.transformersCount,
    required this.lastInspection,
    required this.operatorName,
  });

  Map<String, String> toMap() {
    return {
      'Substation ID': substationId,
      'Capacity (MVA)': capacityMVA,
      'Voltage Levels (kV)': voltageLevelsKV,
      'Status': status,
      'Installation Date': installationDate,
      'Transformers Count': transformersCount,
      'Last Inspection': lastInspection,
      'Operator': operatorName,
    };
  }

  static List<String> getAttributesList() {
    return [
      'Substation ID',
      'Capacity (MVA)',
      'Voltage Levels (kV)',
      'Status',
      'Installation Date',
      'Transformers Count',
      'Last Inspection',
      'Operator',
    ];
  }

  static bool validateAttributes(Map<String, String> attrs) {
    final requiredKeys = getAttributesList();
    return requiredKeys.every((key) => attrs[key]?.isNotEmpty ?? false);
  }
}

/// TRANSMISSION LINE ATTRIBUTES MODEL
class TransmissionLineAttributes {
  final String lineId;
  final String voltage;
  final String circuits;
  final String length;
  final String conductorType;
  final String status;
  final String owner;
  final String constructionYear;

  TransmissionLineAttributes({
    required this.lineId,
    required this.voltage,
    required this.circuits,
    required this.length,
    required this.conductorType,
    required this.status,
    required this.owner,
    required this.constructionYear,
  });

  Map<String, String> toMap() {
    return {
      'Line ID': lineId,
      'Voltage (kV)': voltage,
      'Circuits': circuits,
      'Length (km)': length,
      'Conductor Type': conductorType,
      'Status': status,
      'Owner': owner,
      'Construction Year': constructionYear,
    };
  }

  static List<String> getAttributesList() {
    return [
      'Line ID',
      'Voltage (kV)',
      'Circuits',
      'Length (km)',
      'Conductor Type',
      'Status',
      'Owner',
      'Construction Year',
    ];
  }

  static bool validateAttributes(Map<String, String> attrs) {
    final requiredKeys = getAttributesList();
    return requiredKeys.every((key) => attrs[key]?.isNotEmpty ?? false);
  }
}

/// SYNC MODEL FOR TRACKING OFFLINE DATA
class SyncRequest {
  final String id;
  final MarkerData markerData;
  final String action; // 'create', 'update', 'delete'
  final DateTime createdAt;
  final bool isSynced;

  SyncRequest({
    required this.id,
    required this.markerData,
    required this.action,
    required this.createdAt,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'markerData': markerData.toJson(),
      'action': action,
      'createdAt': createdAt.toIso8601String(),
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory SyncRequest.fromMap(Map<String, dynamic> map) {
    return SyncRequest(
      id: map['id'] ?? '',
      markerData: MarkerData.fromJson(map['markerData'] ?? {}),
      action: map['action'] ?? 'create',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      isSynced: (map['isSynced'] ?? 0) == 1,
    );
  }
}
