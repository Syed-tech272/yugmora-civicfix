// Web implementation of VoiceController using the Web Speech API.
// No external package: we talk to window.SpeechRecognition directly via
// dart:js_interop. Supported in Chrome/Edge (and their mobile versions).
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'voice_input.dart';

class _WebVoice implements VoiceController {
  JSObject? _rec;

  String get _ctorName => globalContext.has('SpeechRecognition')
      ? 'SpeechRecognition'
      : 'webkitSpeechRecognition';

  @override
  bool get isSupported =>
      globalContext.has('SpeechRecognition') ||
      globalContext.has('webkitSpeechRecognition');

  @override
  void start({
    required String lang,
    required void Function(String text) onResult,
    required void Function() onEnd,
    void Function(String error)? onError,
  }) {
    if (!isSupported) {
      onError?.call('This browser has no speech recognition. Try Chrome or Edge.');
      onEnd();
      return;
    }
    try {
      final ctor = globalContext.getProperty(_ctorName.toJS) as JSFunction;
      final rec = ctor.callAsConstructor<JSObject>();
      rec.setProperty('lang'.toJS, lang.toJS);
      rec.setProperty('interimResults'.toJS, false.toJS);
      rec.setProperty('continuous'.toJS, false.toJS);
      rec.setProperty('maxAlternatives'.toJS, 1.toJS);

      rec.setProperty(
        'onresult'.toJS,
        (JSObject event) {
          try {
            final results = event.getProperty('results'.toJS) as JSObject;
            final first = results.getProperty('0'.toJS) as JSObject; // SpeechRecognitionResult
            final alt = first.getProperty('0'.toJS) as JSObject; // SpeechRecognitionAlternative
            final transcript = (alt.getProperty('transcript'.toJS) as JSString).toDart;
            onResult(transcript);
          } catch (_) {
            // ignore a malformed result event
          }
        }.toJS,
      );

      rec.setProperty(
        'onerror'.toJS,
        (JSObject event) {
          final err = event.getProperty('error'.toJS);
          onError?.call(err == null ? 'speech error' : err.toString());
        }.toJS,
      );

      rec.setProperty(
        'onend'.toJS,
        (JSObject event) {
          onEnd();
        }.toJS,
      );

      rec.callMethod('start'.toJS);
      _rec = rec;
    } catch (e) {
      onError?.call('Could not start voice input: $e');
      onEnd();
    }
  }

  @override
  void stop() {
    try {
      _rec?.callMethod('stop'.toJS);
    } catch (_) {}
    _rec = null;
  }
}

VoiceController makeVoiceController() => _WebVoice();
