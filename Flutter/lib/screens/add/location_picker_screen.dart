import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/map_pin.dart';
import '../../widgets/screen_header.dart';

/// Full-screen Google Map where the user taps to drop a pin on the restaurant.
/// Pops with the chosen [LatLng].
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  final LatLng? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  LatLng? _picked;

  @override
  void initState() {
    super.initState();
    _picked = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Pick location'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                picked == null
                    ? 'Zoom in and tap the map where the restaurant is.'
                    : '${picked.latitude.toStringAsFixed(5)}, ${picked.longitude.toStringAsFixed(5)}',
                style: TextStyle(color: FoodColors.mute, fontSize: 13.5),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: picked ?? hyderabad,
                      zoom: picked == null ? 11.5 : 16,
                    ),
                    style: foodMapStyle,
                    markers: {
                      if (picked != null)
                        Marker(
                          markerId: const MarkerId('picked'),
                          position: picked,
                          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
                        ),
                    },
                    onTap: (point) => setState(() => _picked = point),
                    zoomControlsEnabled: true,
                    mapToolbarEnabled: false,
                    myLocationButtonEnabled: false,
                    compassEnabled: false,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: FoodButton(
                label: 'Use this location',
                icon: Icons.check,
                onPressed: picked == null ? null : () => Navigator.of(context).pop(picked),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
