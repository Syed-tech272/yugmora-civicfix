// Non-web fallback: speech recognition not available.
import 'voice_input.dart';

class _StubVoice implements VoiceController {
  @override
  bool get isSupported => false;

  @override
  void start({
    required String lang,
    required void Function(String text, bool isFinal) onResult,
    required void Function() onEnd,
    void Function(String error)? onError,
  }) {
    onError?.call('Voice input is only available in the web app.');
    onEnd();
  }

  @override
  void stop() {}
}

VoiceController makeVoiceController() => _StubVoice();
