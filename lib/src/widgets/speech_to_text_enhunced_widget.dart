import 'dart:async';

import 'package:flutter/material.dart';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:vibration/vibration.dart';

import 'blinking_indicator_widget.dart';
import '../proxy.dart';
import '../types.dart';

class SpeechToTextEnhunced extends StatefulWidget {
  final Widget recordingState;
  final Locale? initialLocale;
  final SupportedLanguages supportedLanguages;
  final Widget blinkingIndicator;
  final ListenButtonBuilder listenButtonBuilder;
  final void Function(SpeechRecognitionResult)? onResult;
  final void Function(SpeechRecognitionError error)? onErrorListener;
  final void Function(Object error)? onErrorInitialized;

  const SpeechToTextEnhunced({
    super.key,
    required this.recordingState,
    required this.onResult,
    this.blinkingIndicator = const BlinkingIndicator(),
    this.supportedLanguages = const {'en': 'en-US'},
    required this.listenButtonBuilder,
    this.initialLocale,
    this.onErrorListener,
    this.onErrorInitialized,
  });

  @override
  State<SpeechToTextEnhunced> createState() => _SpeechToTextEnhuncedState();
}

class _SpeechToTextEnhuncedState extends State<SpeechToTextEnhunced> {
  late final String _instanceId;
  bool _isListening = false;
  Locale _currentLocale = Locale('en', 'US');

  @override
  void initState() {
    super.initState();
    _initSpeechState().then((_) => setState(() {}));
  }

  Future<void> _initSpeechState() async {
    try {
      _instanceId = '${DateTime.now().microsecondsSinceEpoch}_$hashCode';
      _currentLocale = widget.initialLocale ?? _currentLocale;

      await SpeechProxy().initialize();
      SpeechProxy().addListener(_instanceId, _speechListener);
    } catch (error) {
      widget.onErrorInitialized?.call(error);
    }
  }

  Future<void> _speechListener(String status) async {
    _setListening(status == 'listening');
    if (status == 'listening' || status == 'done') {
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: 40);
      }
    }
  }

  void _setListening(bool value) =>
      _isListening != value ? setState(() => _isListening = value) : null;

  Future<void> _startListening() async {
    try {
      SpeechProxy().keyToListen = _instanceId;

      await SpeechProxy().listen(
        listenerId: _instanceId,
        onResult: _onResult,
        localeId: _getLocaleId(),
        onErrorListener: _errorListener,
      );
    } catch (_) {}
  }

  void _onResult(SpeechRecognitionResult result) {
    widget.onResult?.call(result);
  }

  Future<void> _stopListening() async {
    await SpeechProxy().stop();
  }

  void _errorListener(SpeechRecognitionError error) => widget.onErrorListener?.call(error);

  @override
  void dispose() {
    SpeechProxy().removeListener(_instanceId);
    super.dispose();
  }

  String _getLocaleId() {
    final countryCode = (_currentLocale.countryCode ?? _currentLocale.languageCode).toUpperCase();
    final tryToSetFault = '${_currentLocale.languageCode}-$countryCode';

    return widget.supportedLanguages[_currentLocale.languageCode] ?? tryToSetFault;
  }

  @override
  Widget build(BuildContext context) {
    if (!SpeechProxy().isAvailable) {
      return SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (_isListening)
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              widget.blinkingIndicator,
              const SizedBox(width: 12.0),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 196.0),
                child: DefaultTextStyle.merge(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.red.withAlpha(180)),
                  child: widget.recordingState,
                ),
              ),
            ],
          )
        else
          SizedBox.shrink(),
        widget.listenButtonBuilder(_startListening, _stopListening, _isListening),
      ],
    );
  }
}
