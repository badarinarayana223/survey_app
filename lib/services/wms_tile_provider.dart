import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' as ui;
import 'dart:io';

class WMSTileProvider extends TileProvider {
  final String baseUrl;
  final String layer;
  final String version;
  final String crs;
  final String style;

  // ✅ Static cache: failed URLs never hit the network again (per app session)
  static final Set<String> _failedUrls = {};

  // ✅ Static flag: if the base URL is completely unreachable, skip ALL tiles
  static final Set<String> _deadBaseUrls = {};

  WMSTileProvider({
    required this.baseUrl,
    required this.layer,
    this.version = '1.3.0',
    this.crs = 'EPSG:3857',
    this.style = 'Default',
  });

  @override
  ImageProvider getImage(TileCoordinates coords, TileLayer options) {
    // ✅ If this WMS base URL is known dead, return transparent immediately
    if (_deadBaseUrls.contains(baseUrl)) {
      return _transparentTile();
    }

    final bbox = _tileToBbox(
      coords.z.toInt(),
      coords.x.toInt(),
      coords.y.toInt(),
    );

    final url = '$baseUrl'
        '?service=WMS'
        '&version=$version'
        '&request=GetMap'
        '&layers=$layer'
        '&styles=$style'
        '&bbox=${bbox['minX']!.toStringAsFixed(2)},${bbox['minY']!.toStringAsFixed(2)},${bbox['maxX']!.toStringAsFixed(2)},${bbox['maxY']!.toStringAsFixed(2)}'
        '&width=256'
        '&height=256'
        '&crs=$crs'
        '&format=image/png'
        '&transparent=true';

    // ✅ If this exact tile URL previously failed, skip immediately
    if (_failedUrls.contains(url)) {
      return _transparentTile();
    }

    return _WMSImageProvider(
      url: url,
      baseUrl: baseUrl,
      onFailure: (failedUrl) {
        _failedUrls.add(failedUrl);
        if (kDebugMode) {
          print('⚠️ WMS tile cached as failed: $failedUrl');
        }
      },
      onBaseUrlDead: (deadBase) {
        _deadBaseUrls.add(deadBase);
        if (kDebugMode) {
          print('🔴 WMS base URL marked dead (no more requests): $deadBase');
        }
      },
    );
  }

  // ✅ Clear caches (call this when user taps "retry" or re-enables WMS toggle)
  static void clearFailedCache() {
    _failedUrls.clear();
    _deadBaseUrls.clear();
    if (kDebugMode) {
      print('🔄 WMS failed URL cache cleared');
    }
  }

  Map<String, double> _tileToBbox(int z, int x, int y) {
    final n = math.pow(2.0, z).toDouble();
    final metersPerPixel = 40075016.686 / (256 * n);

    final minX = x * 256 * metersPerPixel - 20037508.343;
    final maxX = (x + 1) * 256 * metersPerPixel - 20037508.343;
    final maxY = 20037508.343 - y * 256 * metersPerPixel;
    final minY = 20037508.343 - (y + 1) * 256 * metersPerPixel;

    return {
      'minX': minX,
      'minY': minY,
      'maxX': maxX,
      'maxY': maxY,
    };
  }

  ImageProvider _transparentTile() {
    return MemoryImage(_kTransparentPng);
  }
}

// ✅ Custom ImageProvider: fetches once, reports failure, never retries
class _WMSImageProvider extends ImageProvider<_WMSImageProvider> {
  final String url;
  final String baseUrl;
  final void Function(String url) onFailure;
  final void Function(String baseUrl) onBaseUrlDead;

  const _WMSImageProvider({
    required this.url,
    required this.baseUrl,
    required this.onFailure,
    required this.onBaseUrlDead,
  });

  @override
  Future<_WMSImageProvider> obtainKey(ImageConfiguration config) {
    return SynchronousFuture<_WMSImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
      _WMSImageProvider key,
      ImageDecoderCallback decode,
      ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(decode),
      scale: 1.0,
      informationCollector: () => [DiagnosticsProperty('URL', url)],
    );
  }

  Future<ui.Codec> _loadAsync(ImageDecoderCallback decode) async {
    try {
      final httpClient = HttpClient()
        ..connectionTimeout = const Duration(seconds: 5)
        ..idleTimeout = const Duration(seconds: 5);

      final request = await httpClient
          .getUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 8));

      request.headers.set('User-Agent', 'kptcl_survey/1.0');

      final response = await request.close()
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final bytes = await consolidateHttpClientResponseBytes(response);
        final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
        return decode(buffer);
      } else {
        if (kDebugMode) {
          print('⚠️ WMS HTTP ${response.statusCode} for tile');
        }
        onFailure(url);

        // ✅ Mark entire base URL dead on server errors (not just 404)
        if (response.statusCode == 503 ||
            response.statusCode == 502 ||
            response.statusCode == 500) {
          onBaseUrlDead(baseUrl);
        }
      }
    } on SocketException catch (e) {
      // ✅ Server completely unreachable → mark base URL dead
      if (kDebugMode) {
        print('🔴 WMS unreachable (SocketException): $baseUrl → $e');
      }
      onFailure(url);
      onBaseUrlDead(baseUrl);
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        print('⏱️ WMS timeout: $url → $e');
      }
      onFailure(url);
      onBaseUrlDead(baseUrl);
    } on HandshakeException catch (e) {
      if (kDebugMode) {
        print('🔒 WMS SSL error: $url → $e');
      }
      onFailure(url);
      onBaseUrlDead(baseUrl);
    } catch (e) {
      if (kDebugMode) {
        print('❌ WMS error: $url → $e');
      }
      onFailure(url);
    }

    // ✅ Return transparent tile on ANY failure — no crash, no retry
    final buffer =
    await ui.ImmutableBuffer.fromUint8List(_kTransparentPng);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      other is _WMSImageProvider && url == other.url;

  @override
  int get hashCode => url.hashCode;
}

// ✅ Minimal valid 1×1 transparent PNG
final Uint8List _kTransparentPng = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);