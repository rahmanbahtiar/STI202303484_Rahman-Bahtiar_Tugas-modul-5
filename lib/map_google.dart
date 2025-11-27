import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapGoogle extends StatefulWidget {
  const MapGoogle({super.key});

  @override
  State<MapGoogle> createState() => _MapGoogleState();
}

class _MapGoogleState extends State<MapGoogle> {
  GoogleMapController? controller;
  Position? pos;
  Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    loadLocation();
  }

  Future<void> loadLocation() async {
    var p = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      pos = p;
      markers.add(Marker(
        markerId: const MarkerId("me"),
        position: LatLng(p.latitude, p.longitude),
        infoWindow: const InfoWindow(title: "Posisi Saya"),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final center = pos == null
        ? const LatLng(-7.4246, 109.2332)
        : LatLng(pos!.latitude, pos!.longitude);

    return Scaffold(
      appBar: AppBar(title: const Text("Google Maps")),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: center, zoom: 15),
        myLocationEnabled: true,
        markers: markers,
        onMapCreated: (c) => controller = c,
      ),
    );
  }
}
