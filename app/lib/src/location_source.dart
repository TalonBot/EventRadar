import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationState {
  ready,
  needsPermission,
  denied,
  deniedForever,
  disabled,
  unavailable,
}

class RadarLocation {
  const RadarLocation(this.state, [this.point]);
  final LocationState state;
  final LatLng? point;
}

abstract class LocationSource {
  const LocationSource();
  Future<RadarLocation> locate({bool requestPermission = false});
  Stream<RadarLocation> watch() => const Stream.empty();
}

class DeviceLocationSource extends LocationSource {
  const DeviceLocationSource();

  @override
  Stream<RadarLocation> watch() =>
      Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).map(
        (position) => RadarLocation(
          LocationState.ready,
          LatLng(position.latitude, position.longitude),
        ),
      );

  @override
  Future<RadarLocation> locate({bool requestPermission = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const RadarLocation(LocationState.disabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const RadarLocation(LocationState.deniedForever);
      }
      if (permission == LocationPermission.denied) {
        return RadarLocation(
          requestPermission
              ? LocationState.denied
              : LocationState.needsPermission,
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return RadarLocation(
        LocationState.ready,
        LatLng(position.latitude, position.longitude),
      );
    } on Object {
      return const RadarLocation(LocationState.unavailable);
    }
  }
}
