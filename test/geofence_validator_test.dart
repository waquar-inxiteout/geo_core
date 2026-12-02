import 'package:flutter_test/flutter_test.dart';
import 'package:location_kit/location_kit.dart';

void main() {
  const radius = 100.0;
  const maxAccuracy = 50.0;

  GeofenceCheck check({required double distance, required double accuracy}) {
    return evaluateGeofence(
      distanceMetres: distance,
      accuracyMetres: accuracy,
      radiusMetres: radius,
      maxAccuracyMetres: maxAccuracy,
    );
  }

  test('a fix inside the radius can clock in', () {
    final result = check(distance: 42, accuracy: 12);

    expect(result.isInsideRadius, isTrue);
    expect(result.accuracyAcceptable, isTrue);
    expect(result.canClockIn, isTrue);
    expect(result.reason, ClockInBlockReason.none);
  });

  test('a fix outside the radius cannot clock in', () {
    final result = check(distance: 2450, accuracy: 8);

    expect(result.isInsideRadius, isFalse);
    expect(result.canClockIn, isFalse);
    expect(result.reason, ClockInBlockReason.outsideRadius);
  });

  test('a fix exactly on the radius boundary is inside', () {
    final result = check(distance: radius, accuracy: maxAccuracy);

    expect(result.isInsideRadius, isTrue);
    expect(result.accuracyAcceptable, isTrue);
    expect(result.canClockIn, isTrue);
    expect(result.reason, ClockInBlockReason.none);
  });

  test('a fix just beyond the radius is outside', () {
    final result = check(distance: radius + 0.01, accuracy: 5);

    expect(result.isInsideRadius, isFalse);
    expect(result.canClockIn, isFalse);
    expect(result.reason, ClockInBlockReason.outsideRadius);
  });

  test('accuracy just worse than the limit blocks clock-in', () {
    final result = check(distance: 10, accuracy: maxAccuracy + 0.01);

    expect(result.isInsideRadius, isTrue);
    expect(result.accuracyAcceptable, isFalse);
    expect(result.canClockIn, isFalse);
    expect(result.reason, ClockInBlockReason.accuracyTooLow);
  });

  test('poor accuracy is reported before the out-of-range state', () {
    final result = check(distance: 500, accuracy: 80);

    expect(result.canClockIn, isFalse);
    expect(result.reason, ClockInBlockReason.accuracyTooLow);
  });
}
