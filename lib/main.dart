import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as gc;

import 'map_google.dart';
import 'map_osm.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Event Kampus Locator",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Position? _pos;
  String? _address;
  bool _tracking = false;
  StreamSubscription<Position>? _sub;

  List<Map<String, dynamic>> events = [
    {'title': 'Seminar AI', 'lat': -7.4246, 'lng': 109.2332},
    {'title': 'Job Fair', 'lat': -7.4261, 'lng': 109.2315},
    {'title': 'Expo UKM', 'lat': -7.4229, 'lng': 109.2350},
  ];

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<bool> _checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return false;
    }

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<void> getCurrent() async {
    if (!await _checkPermission()) return;

    Position p = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() => _pos = p);

    final placemarks =
        await gc.placemarkFromCoordinates(p.latitude, p.longitude);

    if (placemarks.isNotEmpty) {
      final m = placemarks.first;
      setState(() =>
          _address = "${m.street}, ${m.locality}, ${m.administrativeArea}");
    }
  }

  Future<void> toggleTracking() async {
    if (_tracking) {
      await _sub?.cancel();
      setState(() => _tracking = false);
      return;
    }

    if (!await _checkPermission()) return;

    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((p) {
      setState(() {
        _pos = p;
        _tracking = true;
      });
    });
  }

  double distanceToEvent(Position me, Map e) {
    return Geolocator.distanceBetween(
        me.latitude, me.longitude, e['lat'], e['lng']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Event Kampus Locator")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Status Lokasi:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            if (_pos != null) ...[
              Text("Lat: ${_pos!.latitude}"),
              Text("Lng: ${_pos!.longitude}"),
              Text("Accuracy: ${_pos!.accuracy.toStringAsFixed(1)} m"),
              Text("Speed: ${(_pos!.speed * 3.6).toStringAsFixed(1)} km/h"),
              if (_address != null) Text("Alamat: $_address"),
            ] else
              const Text("Belum ada data."),

            const SizedBox(height: 20),

            Row(
              children: [
                ElevatedButton(
                    onPressed: getCurrent, child: const Text("Get Current")),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: toggleTracking,
                  child:
                      Text(_tracking ? "Stop Tracking" : "Start Tracking"),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Text("Event Terdekat:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: _pos == null
                  ? const Text("Ambil lokasi dulu.")
                  : ListView(
                      children: events.map((e) {
                        double d = distanceToEvent(_pos!, e);
                        return ListTile(
                          leading: const Icon(Icons.event),
                          title: Text(e['title']),
                          subtitle: Text("${d.toStringAsFixed(0)} meter"),
                        );
                      }).toList(),
                    ),
            ),

            Row(
              children: [
                OutlinedButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MapGoogle())),
                    child: const Text("Google Maps")),
                const SizedBox(width: 8),
                OutlinedButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MapOSM())),
                    child: const Text("OSM")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
