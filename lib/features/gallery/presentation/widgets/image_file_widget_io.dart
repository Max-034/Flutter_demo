import 'dart:io';

import 'package:flutter/material.dart';

/// Shows an image from a local file path. Used only on iOS/Android.
Widget imageFileWidget(String path, {required BoxFit fit, required Widget errorWidget}) {
  return Image.file(
    File(path),
    fit: fit,
    errorBuilder: (_, __, ___) => errorWidget,
  );
}
