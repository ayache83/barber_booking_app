import 'package:latlong2/latlong.dart';

class LocationUtils {
  static const Distance _distance = Distance();

  /// Calculates distance in meters between two points
  static double calculateDistanceMeters(LatLng point1, LatLng point2) {
    return _distance(point1, point2);
  }

  /// Calculates distance in kilometers between two points
  static double calculateDistanceKilometers(LatLng point1, LatLng point2) {
    return _distance.as(LengthUnit.Kilometer, point1, point2);
  }

  /// Returns a formatted distance string (e.g., "1.2 km" or "500 m")
  static String formatDistance(LatLng? point1, LatLng? point2) {
    if (point1 == null || point2 == null) return '';

    final meters = calculateDistanceMeters(point1, point2);
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} م';
    } else {
      final km = meters / 1000;
      return '${km.toStringAsFixed(1)} كم';
    }
  }
}
