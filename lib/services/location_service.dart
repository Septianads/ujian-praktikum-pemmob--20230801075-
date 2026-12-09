import 'package:geolocator/geolocator.dart';

class LocationService {
  static const double fallbackLatitude = -6.1754;
  static const double fallbackLongitude = 106.8272;

  Future<Map<String, double>> getCurrentLocation() async {
    try {
      bool enabled =
      await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        return _fallback();
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _fallback();
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
      };
    } catch (e) {
      return _fallback();
    }
  }

  Map<String, double> _fallback() {
    return {
      'latitude': fallbackLatitude,
      'longitude': fallbackLongitude,
    };
  }
}