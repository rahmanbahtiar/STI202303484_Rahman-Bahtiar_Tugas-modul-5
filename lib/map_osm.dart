import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class MapOSM extends StatefulWidget {
  const MapOSM({super.key});

  @override
  State<MapOSM> createState() => _MapOSMState();
}

class _MapOSMState extends State<MapOSM> {
  Position? pos;
  final mapController = MapController();

  @override
  void initState() {
    super.initState();
    loadLocation();
  }

  Future<void> loadLocation() async {
    var p = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium);

    setState(() => pos = p);
  }

  @override
  Widget build(BuildContext context) {
    final center = pos == null
        ? LatLng(-7.4246, 109.2332)
        : LatLng(pos!.latitude, pos!.longitude);

    return Scaffold(
      appBar: AppBar(title: const Text("OpenStreetMap")),
      body: FlutterMap(
        mapController: mapController,
        options: MapOptions(initialCenter: center, initialZoom: 15),
        children: [
          TileLayer(
              urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png"),
          MarkerLayer(markers: [
            Marker(
              point: center,
              width: 40,
              height: 40,
              child:
                  const Icon(Icons.location_pin, color: Colors.red, size: 40),
            )
          ])
        ],
      ),
    );
  }
}
