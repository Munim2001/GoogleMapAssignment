import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Userlocation extends StatefulWidget {
  const Userlocation({super.key});

  @override
  State<Userlocation> createState() => _UserlocationState();
}

class _UserlocationState extends State<Userlocation> {
  GoogleMapController? _mapController;

  Position? currentPosition;
  StreamSubscription<Position>? _positionStream;

  Marker? _currentMarker;
  final Set<Polyline> _polylines = {};
  final List<LatLng> _polylineCoordinates = [];

  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    _startLocationUpdates();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  /// Request Permission
  Future<void> _checkPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    }
  }

  /// Start continuous updates every 10 seconds
  Future<void> _startLocationUpdates() async {
    await _checkPermission();

    LocationSettings locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );

    _positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position position) {
      _updateLocation(position);
    });
  }

  /// Update Map, Marker & Polyline
  void _updateLocation(Position position) {
    LatLng newLatLng = LatLng(position.latitude, position.longitude);

    setState(() {
      currentPosition = position;

      // Add to polyline list
      _polylineCoordinates.add(newLatLng);

      // Update marker
      _currentMarker = Marker(
        markerId: const MarkerId("current_location"),
        position: newLatLng,
        infoWindow: InfoWindow(
          title: "My Current Location",
          snippet:
              "Lat: ${position.latitude}, Lng: ${position.longitude}",
        ),
      );

      // Update polyline
      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: const PolylineId("route"),
          points: _polylineCoordinates,
          color: Colors.blue,
          width: 5,
        ),
      );
    });

    // Smooth camera animation
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(newLatLng),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Location Map"),
        centerTitle: true,
      ),
      body: GoogleMap(
        initialCameraPosition: _initialCameraPosition,
        myLocationEnabled: true,
        markers: _currentMarker != null ? {_currentMarker!} : {},
        polylines: _polylines,
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
      ),
    );
  }
}
