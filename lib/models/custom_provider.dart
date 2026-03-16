import 'package:flutter/cupertino.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Custom WMS tile provider that converts z/x/y to bbox
class WmsTileProvider extends TileProvider {
  final String baseUrl;
  final String layers;
  final String styles;
  final String crs;
  final String format;

  WmsTileProvider({
    required this.baseUrl,
    required this.layers,
    this.styles = 'Default',
    this.crs = 'EPSG:3857',
    this.format = 'image/png',
  });

  @override
  ImageProvider getImage(TileCoordinates coords, TileLayer options) {
    // Convert z/x/y to bbox
    final bbox = _getTileBounds(coords.z, coords.x, coords.y);

    final url = '$baseUrl'
        '?service=WMS'
        '&version=1.3.0'
        '&request=GetMap'
        '&bbox=${bbox['minx']},${bbox['miny']},${bbox['maxx']},${bbox['maxy']}'
        '&width=256'
        '&height=256'
        '&layers=$layers'
        '&styles=$styles'
        '&crs=$crs'
        '&format=$format'
        '&transparent=true';

    return NetworkImage(url);
  }

  /// Convert tile coordinates to bounding box
  Map<String, double> _getTileBounds(int z, int x, int y) {
    const double EARTH_RADIUS = 6371000; // meters
    const double EARTH_CIRCUMFERENCE = 2 * 3.14159265359 * EARTH_RADIUS;

    final tileSize = EARTH_CIRCUMFERENCE / (1 << z);
    final minx = -EARTH_CIRCUMFERENCE / 2 + x * tileSize;
    final maxy = EARTH_CIRCUMFERENCE / 2 - y * tileSize;
    final maxx = minx + tileSize;
    final miny = maxy - tileSize;

    return {
      'minx': minx,
      'miny': miny,
      'maxx': maxx,
      'maxy': maxy,
    };
  }
}