/// Build-time flag:
/// - default: false (runs without Firebase config)
/// - enable:  flutter run --dart-define=USE_FIREBASE=true
const bool kUseFirebase = bool.fromEnvironment('USE_FIREBASE', defaultValue: false);

