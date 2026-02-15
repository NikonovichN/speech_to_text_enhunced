import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class SpeechProxy {
  static final SpeechProxy _instance = SpeechProxy._internal();

  final SpeechToText _speech = SpeechToText();

  final Map<String, Function(String)> _listeners = {};

  factory SpeechProxy() => _instance;

  String _keyToListen = '';

  SpeechProxy._internal();

  void addListener(String id, Function(String) listener) {
    _listeners[id] = listener;
  }

  void removeListener(String id) {
    _listeners.remove(id);
  }

  void _statusListener(String status) {
    for (final key in _listeners.keys) {
      if (_keyToListen == key) {
        final listener = _listeners[key];
        listener?.call(status);
      }
    }
  }

  set keyToListen(String key) => _keyToListen = key;

  Future<bool> initialize() async {
    final initialized = await _speech.initialize();
    if (initialized && _speech.statusListener != _statusListener) {
      _speech.statusListener = _statusListener;
    }
    return initialized;
  }

  Future<dynamic> listen({
    required String listenerId,
    required void Function(SpeechRecognitionResult) onResult,
    required void Function(SpeechRecognitionError) onErrorListener,
    String? localeId,
  }) async {
    if (_listeners.containsKey(listenerId)) {
      _speech.errorListener = onErrorListener;
      return _speech.listen(
        pauseFor: const Duration(seconds: 10),
        onResult: onResult,
        localeId: localeId,
      );
    }
    return false;
  }

  Future<void> stop() async => await _speech.stop();

  bool get isAvailable => _speech.isAvailable;
}
