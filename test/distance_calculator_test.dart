import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:location_kit/location_kit.dart';

void main() {
  // City-centre coordinates used only to check known route lengths.
  const delhiLatitude = 28.6139;
  const delhiLongitude = 77.2090;
  const mumbaiLatitude = 19.0760;
  const mumbaiLongitude = 72.8777;
  const bengaluruLatitude = 12.9716;
  const bengaluruLongitude = 77.5946;

  test('same coordinates are 0 metres apart', () {
    final distance = calculateDistance(
      startLatitude: delhiLatitude,
      startLongitude: delhiLongitude,
      endLatitude: delhiLatitude,
      endLongitude: delhiLongitude,
    );

    expect(distance, closeTo(0, 0.000001));
  });

  test('Delhi to Mumbai is about 1,148 km', () {
    final distance = calculateDistance(
      startLatitude: delhiLatitude,
      startLongitude: delhiLongitude,
      endLatitude: mumbaiLatitude,
      endLongitude: mumbaiLongitude,
    );

    expect(distance, closeTo(1148095, 5000));
  });

  test('Delhi to Bengaluru is about 1,740 km', () {
    final distance = calculateDistance(
      startLatitude: delhiLatitude,
      startLongitude: delhiLongitude,
      endLatitude: bengaluruLatitude,
      endLongitude: bengaluruLongitude,
    );

    expect(distance, closeTo(1739802, 5000));
  });

  test('nearby coordinates are a short distance in metres', () {
    final distance = calculateDistance(
      startLatitude: 28.6139,
      startLongitude: 77.2090,
      endLatitude: 28.6149,
      endLongitude: 77.2090,
    );

    // 0.001 degree of latitude is about 111 metres.
    expect(distance, closeTo(111.19, 0.5));
    expect(distance, lessThan(1000));
  });

  test('one degree along the equator is about 111.2 km', () {
    final distance = calculateDistance(
      startLatitude: 0,
      startLongitude: 0,
      endLatitude: 0,
      endLongitude: 1,
    );

    final oneDegree = 2 * math.pi * earthRadiusMetres / 360;
    expect(distance, closeTo(oneDegree, 0.01));
  });

  test('antipodal points are about half the Earth circumference', () {
    final distance = calculateDistance(
      startLatitude: 0,
      startLongitude: 0,
      endLatitude: 0,
      endLongitude: 180,
    );

    expect(distance, closeTo(math.pi * earthRadiusMetres, 0.01));
  });

  test('crossing the date line uses the shorter arc', () {
    final distance = calculateDistance(
      startLatitude: 0,
      startLongitude: 179.5,
      endLatitude: 0,
      endLongitude: -179.5,
    );

    final oneDegree = 2 * math.pi * earthRadiusMetres / 360;
    expect(distance, closeTo(oneDegree, 0.01));
    expect(distance, lessThan(500000));
  });

  test('negative latitude and longitude are calculated correctly', () {
    // Sydney to Melbourne, about 713 km.
    final distance = calculateDistance(
      startLatitude: -33.8688,
      startLongitude: 151.2093,
      endLatitude: -37.8136,
      endLongitude: 144.9631,
    );

    expect(distance, closeTo(713427, 2000));
  });

  test('distance from A to B equals distance from B to A', () {
    const startLatitude = -33.8688;
    const startLongitude = 151.2093;
    const endLatitude = 51.5074;
    const endLongitude = -0.1278;

    final forward = calculateDistance(
      startLatitude: startLatitude,
      startLongitude: startLongitude,
      endLatitude: endLatitude,
      endLongitude: endLongitude,
    );
    final reverse = calculateDistance(
      startLatitude: endLatitude,
      startLongitude: endLongitude,
      endLatitude: startLatitude,
      endLongitude: startLongitude,
    );

    expect(forward, closeTo(reverse, 0.001));
  });

  test('distance text uses metres under 1 km and kilometres from 1 km', () {
    expect(formatDistance(450), '450 m');
    expect(formatDistance(2450), '2.45 km');
    expect(distanceUnitName(450), 'Metres');
    expect(distanceUnitName(2450), 'Kilometres');
  });
}
