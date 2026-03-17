
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/marker_data.dart';

class StorageService {
  static const String _markersKey = 'markers';

  Future<void> saveMarker(MarkerData marker) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final markers = await getAllMarkers();
      markers.add(marker);

      final jsonList = markers.map((m) => jsonEncode(m.toJson())).toList();
      await prefs.setStringList(_markersKey, jsonList);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving marker: $e');
      }
    }
  }

  Future<List<MarkerData>> getAllMarkers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList(_markersKey) ?? [];

      return jsonList
          .map((json) => MarkerData.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading markers: $e');
      }
      return [];
    }
  }

  Future<void> deleteMarker(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final markers = await getAllMarkers();
      markers.removeWhere((m) => m.id == id);

      final jsonList = markers.map((m) => jsonEncode(m.toJson())).toList();
      await prefs.setStringList(_markersKey, jsonList);
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting marker: $e');
      }
    }
  }

  Future<void> updateMarker(MarkerData marker) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final markers = await getAllMarkers();
      final index = markers.indexWhere((m) => m.id == marker.id);

      if (index != -1) {
        markers[index] = marker;
        final jsonList = markers.map((m) => jsonEncode(m.toJson())).toList();
        await prefs.setStringList(_markersKey, jsonList);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating marker: $e');
      }
    }
  }
}
