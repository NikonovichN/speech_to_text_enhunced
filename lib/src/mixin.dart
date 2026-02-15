import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

import 'proxy.dart';
import 'utils.dart';

mixin HandleSpeechMixinWithInput<T extends StatefulWidget> on State<T> {
  final scrollTextControllerMixin = ScrollController();
  bool _isOriginalTextSaved = false;
  String _originalText = '';

  Future<void> stopListenSpeech() async => await SpeechProxy().stop();

  void setMessage(String recognizedWords, TextEditingController textController, {int? maxLength}) {
    final speech = recognizedWords.trim();

    String text = (_originalText.isNotEmpty ? '$_originalText $speech' : speech).capitalize;
    if (maxLength != null && text.length > maxLength) {
      text = text.substring(0, maxLength);
      Future.delayed(Duration(milliseconds: 0), SpeechProxy().stop);
    }

    textController.text = text;
    scrollTextControllerMixin.jumpTo(scrollTextControllerMixin.position.maxScrollExtent);
  }

  void onResultMixin(
    SpeechRecognitionResult result,
    TextEditingController textController, {
    int? maxLength,
  }) {
    if (!mounted) return;

    if (result.finalResult) {
      setMessage(result.recognizedWords, textController, maxLength: maxLength);
      setState(() {
        _originalText = '';
        _isOriginalTextSaved = false;
      });
    } else {
      if (!_isOriginalTextSaved) {
        _originalText = textController.text;
        setState(() => _isOriginalTextSaved = true);
      }
      setMessage(result.recognizedWords, textController, maxLength: maxLength);
    }
  }

  @override
  void dispose() {
    // print('HandleSpeechMixinWithInput $hashCode');
    // print('HandleSpeechMixinWithInput scrollTextControllerMixin ${scrollTextControllerMixin.hashCode}');
    scrollTextControllerMixin.dispose();
    super.dispose();
  }
}
