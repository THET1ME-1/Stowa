import 'package:flutter/widgets.dart';

/// Кадр HTML на сайте — `iframe`; здесь, вне браузера, его нет.
const htmlFrameInBrowser = false;

Widget htmlFrame({required String document, required ValueChanged<double> onHeight, required double height, VoidCallback? onTap, ValueChanged<Uri>? onLink}) =>
    const SizedBox.shrink();
