import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class Userlocation extends StatefulWidget {
  const Userlocation({super.key});

  @override
  State<Userlocation> createState() => _UserlocationState();
}

class _UserlocationState extends State<Userlocation> {
  Position? currentPosition;
  StreamSubscription? listenSubscriber;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('User Location Display'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Úser Location'),
            TextButton(onPressed: getCurrentLocation, child: Text('Get User Location'))
          ],
        ),
      ),
    );
  }


  Future<void> getCurrentLocation() async {
    final LocationPermission locationPermission = await Geolocator.checkPermission();

    if (locationPermission == LocationPermission.whileInUse || locationPermission == LocationPermission.always) {
      final bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (isGpsEnabled) {
        Position position = await Geolocator.getCurrentPosition();
        setState(() {
          currentPosition = position;
        });
        print(position);
      } else {
        await Geolocator.openLocationSettings();
      }
    } else {
      final LocationPermission permission = await Geolocator.requestPermission();
      if (locationPermission == LocationPermission.whileInUse || locationPermission == LocationPermission.always) {
        getCurrentLocation();
      }
    }
  }

   Future<void> getContinuousCurrentLocation() async {
    final LocationPermission locationPermission = await Geolocator.checkPermission();

    if (locationPermission == LocationPermission.whileInUse || locationPermission == LocationPermission.always) {
      final bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (isGpsEnabled) {
        listenSubscriber = await Geolocator.getPositionStream().listen((position) {
          setState(() {
            currentPosition = position;
          });
        });
        
      } else {
        await Geolocator.openLocationSettings();
      }
    } else {
      final LocationPermission permission = await Geolocator.requestPermission();
      if (locationPermission == LocationPermission.whileInUse || locationPermission == LocationPermission.always) {
        getCurrentLocation();
      }
    }
  }
}