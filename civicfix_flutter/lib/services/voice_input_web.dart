// Web implementation of VoiceController using the Web Speech API.
// No external package: we talk to window.SpeechRecognition directly via
// dart:js_interop. Supported in Chrome/Edge (and their mobile versions).
//
// Designed to KEEP LISTENING: continuous mode, only final chunks are emitted
// (so text isn't duplicated), and it auto-restarts on a silence-triggered end
// so a pause doesn't cut the user off. It only truly stops when stop() is
// called or the mic is denied.
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'voice_input.dart';

class _WebVoice implements VoiceController {
  JSObject? _rec;
  bool _active = false; // true while the user wants to keep dictating

  String _lang = 'en-IN';
  void Function(String text, bool isFinal)? _onResult;
  void Function()? _onEnd;
  void Function(String error)? _onError;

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
    required void Function(String text, bool isFinal) onResult,
    required void Function() onEnd,
    void Function(String error)? onError,
  }) {
    if (!isSupported) {
      onError?.call('This browser has no speech recognition. Try Chrome or Edge.');
      onEnd();
      return;
    }
    _lang = lang;
    _onResult = onResult;
    _onEnd = onEnd;
    _onError = onError;
    _active = true;
    _spin();
  }

  // Create a recognition instance and start it. Called again on auto-restart.
  void _spin() {
    try {
      final ctor = globalContext.getProperty(_ctorName.toJS) as JSFunction;
      final rec = ctor.callAsConstructor<JSObject>();
      rec.setProperty('lang'.toJS, _lang.toJS);
      rec.setProperty('interimResults'.toJS, true.toJS); // live, word-by-word
      rec.setProperty('continuous'.toJS, true.toJS); // don't stop at the first pause
      rec.setProperty('maxAlternatives'.toJS, 1.toJS);

      rec.setProperty(
        'onresult'.toJS,
        (JSObject event) {
          try {
            final results = event.getProperty('results'.toJS) as JSObject;
            final len = (results.getProperty('length'.toJS) as JSNumber).toDartInt;
            final startIdx = (event.getProperty('resultIndex'.toJS) as JSNumber).toDartInt;
            // Final chunks committed in THIS event, plus the current interim tail.
            final finalBuf = StringBuffer();
            final interimBuf = StringBuffer();
            for (var i = startIdx; i < len; i++) {
              final r = results.getProperty(i.toString().toJS) as JSObject;
              final isFinal = (r.getProperty('isFinal'.toJS) as JSBoolean?)?.toDart ?? false;
              final alt = r.getProperty('0'.toJS) as JSObject;
              final t = (alt.getProperty('transcript'.toJS) as JSString).toDart;
              (isFinal ? finalBuf : interimBuf).write(t);
            }
            final fin = finalBuf.toString().trim();
            final interim = interimBuf.toString().trim();
            // Commit finalized text first, then show the live tail.
            if (fin.isNotEmpty) _onResult?.call(fin, true);
            if (interim.isNotEmpty) _onResult?.call(interim, false);
          } catch (_) {
            // ignore a malformed result event
          }
        }.toJS,
      );

      rec.setProperty(
        'onerror'.toJS,
        (JSObject event) {
          final err = (event.getProperty('error'.toJS)?.toString()) ?? 'speech error';
          // Permission / hardware errors are fatal — stop and report.
          if (err.contains('not-allowed') ||
              err.contains('service-not-allowed') ||
              err.contains('audio-capture')) {
            _active = false;
            _onError?.call(
                'Microphone blocked. Allow mic access in the browser, then try again.');
          }
          // 'no-speech' / 'aborted' are normal — onend will auto-restart.
        }.toJS,
      );

      rec.setProperty(
        'onend'.toJS,
        (JSObject event) {
          if (_active) {
            // Silence ended this round; keep listening unless the user stopped.
            try {
              _spin();
            } catch (_) {
              _active = false;
              _onEnd?.call();
            }
          } else {
            _onEnd?.call();
          }
        }.toJS,
      );

      rec.callMethod('start'.toJS);
      _rec = rec;
    } catch (e) {
      _active = false;
      _onError?.call('Could not start voice input: $e');
      _onEnd?.call();
    }
  }

  @override
  void stop() {
    _active = false; // tell onend not to restart
    try {
      _rec?.callMethod('stop'.toJS);
    } catch (_) {}
    _rec = null;
  }
}

VoiceController makeVoiceController() => _WebVoice();
