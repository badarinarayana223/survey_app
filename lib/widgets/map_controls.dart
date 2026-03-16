
import 'package:flutter/material.dart';

class MapControls extends StatelessWidget {
  final bool isSatelliteView;
  final VoidCallback onToggleSatellite;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const MapControls({
    Key? key,
    required this.isSatelliteView,
    required this.onToggleSatellite,
    required this.onZoomIn,
    required this.onZoomOut,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Satellite Toggle Button
        FloatingActionButton(
          heroTag: 'satellite',
          onPressed: onToggleSatellite,
          backgroundColor: isSatelliteView ? Colors.blue : Colors.grey,
          mini: true,
          child: const Icon(Icons.satellite),
        ),
        const SizedBox(height: 8),
        // Zoom In Button
        FloatingActionButton(
          heroTag: 'zoom_in',
          onPressed: onZoomIn,
          backgroundColor: Colors.white,
          mini: true,
          child: const Icon(Icons.add, color: Colors.blue),
        ),
        const SizedBox(height: 8),
        // Zoom Out Button
        FloatingActionButton(
          heroTag: 'zoom_out',
          onPressed: onZoomOut,
          backgroundColor: Colors.white,
          mini: true,
          child: const Icon(Icons.remove, color: Colors.blue),
        ),
      ],
    );
  }
}
