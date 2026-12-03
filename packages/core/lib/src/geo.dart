import 'dart:math' as math;

import 'package:meta/meta.dart';

@immutable
class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;

  /// Great-circle distance in kilometres (haversine).
  double distanceKmTo(GeoPoint other) {
    const earthKm = 6371.0;
    final dLat = _rad(other.lat - lat);
    final dLng = _rad(other.lng - lng);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(lat)) * math.cos(_rad(other.lat)) * math.pow(math.sin(dLng / 2), 2);
    return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _rad(double deg) => deg * math.pi / 180;

  @override
  bool operator ==(Object other) => other is GeoPoint && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);

  @override
  String toString() => 'GeoPoint($lat, $lng)';
}

/// Simple ETA estimate used until a routing API is justified (architecture §1, maps):
/// road distance ≈ straight line × 1.4, divided by vehicle speed, plus prep time.
int estimateEtaMinutes({
  required double straightLineKm,
  required int prepMinutes,
  double speedKmh = 22,
  double roadFactor = 1.4,
}) {
  final travel = straightLineKm * roadFactor / speedKmh * 60;
  return (prepMinutes + travel).ceil();
}
