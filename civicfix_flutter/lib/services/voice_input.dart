// CivicFix — voice-to-text for the complaint form.
// Uses the browser's built-in Web Speech API on web (free, no API key, supports
// Hindi/Telugu/English). On non-web platforms it falls back to "unsupported".
// Platform split keeps `flutter analyze` green everywhere.
import 'voice_input_stub.dart'
    if (dart.library.js_interop) 'voice_input_web.dart';

/// Controls a single speech-recognition session.
abstract class VoiceController {
  /// True when the current platform/browser can do speech recognition.
  bool get isSupported;

  /// Start listening in [lang] (BCP-47, e.g. "hi-IN", "te-IN", "en-IN").
  /// [onResult] gets the recognized text as it comes: `isFinal` is false for a
  /// live (still-changing) guess and true when that chunk is committed.
  /// [onEnd] fires when listening stops.
  void start({
    required String lang,
    required void Function(String text, bool isFinal) onResult,
    required void Function() onEnd,
    void Function(String error)? onError,
  });

  /// Stop listening early.
  void stop();
}

/// Platform-provided factory (stub or web implementation).
VoiceController createVoiceController() => makeVoiceController();
