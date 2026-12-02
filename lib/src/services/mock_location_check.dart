/// Result of reading the platform mock-location flag.
enum LocationVerdict { genuine, suspicious }

/// A mock-location verdict and the reason behind it.
class MockLocationResult {
  const MockLocationResult({required this.verdict, required this.reason});

  final LocationVerdict verdict;
  final String reason;

  bool get isGenuine => verdict == LocationVerdict.genuine;

  String get label => verdict.name;
}

/// Reads [isMocked] and returns genuine or suspicious, with a reason.
///
/// This is a preview of the platform flag. A backend should make its own
/// decision from the coordinates sent with a clock-in.
MockLocationResult checkMockLocation({required bool isMocked}) {
  if (isMocked) {
    return const MockLocationResult(
      verdict: LocationVerdict.suspicious,
      reason: 'The device marked this GPS fix as a mock location.',
    );
  }
  return const MockLocationResult(
    verdict: LocationVerdict.genuine,
    reason: 'The device did not mark this GPS fix as mock.',
  );
}
