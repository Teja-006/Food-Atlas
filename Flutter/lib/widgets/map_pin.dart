import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Hyderabad city centre, used when no restaurant has coordinates.
const hyderabad = LatLng(17.3850, 78.4867);

/// Warm map style matching the app palette (Google Maps JSON style).
const foodMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#f5ecdc"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#6b4a2b"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#fbf7f0"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#f0d9b5"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#d6e2dc"}]},
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]}
]
''';

/// Small, non-interactive Google map showing a single restaurant.
class MiniMap extends StatelessWidget {
  const MiniMap({super.key, required this.lat, required this.lng, this.onTap});

  final double lat;
  final double lng;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(lat, lng);
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 118,
          height: 88,
          child: IgnorePointer(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: point, zoom: 15),
              style: foodMapStyle,
              markers: {
                Marker(
                  markerId: const MarkerId('restaurant'),
                  position: point,
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
                ),
              },
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              scrollGesturesEnabled: false,
              zoomGesturesEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
            ),
          ),
        ),
      ),
    );
  }
}
