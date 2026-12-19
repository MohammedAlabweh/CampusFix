/// Where the CampusFix .NET API runs.
///
/// iPhone simulator and web: localhost works.
/// Android emulator: run with --dart-define=API_URL=http://10.0.2.2:5080
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:5080');

/// Demo student until real sign-in is built. In the real app these come
/// from the student's UWE account and accommodation record.
class DemoStudent {
  static const studentNumber = '24000000';
  static const flat = 'Wallscourt Park · Block 7 · Flat 3';
}
