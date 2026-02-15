import 'package:flutter/cupertino.dart';

typedef SupportedLanguages = Map<String, String>;

typedef ListenButtonBuilder =
    Widget Function(VoidCallback onStartListening, VoidCallback onStopListening, bool listening);
