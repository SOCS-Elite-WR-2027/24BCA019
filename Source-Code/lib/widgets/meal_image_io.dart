import 'dart:io';
import 'package:flutter/material.dart';

Widget buildPlatformImage({
  required String path,
  required BoxFit fit,
  required Widget Function() errorBuilder,
}) {
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      fit: fit,
      errorBuilder: (_, __, ___) => errorBuilder(),
    );
  }
  final file = File(path);
  if (!file.existsSync()) {
    return errorBuilder();
  }
  return Image.file(
    file,
    fit: fit,
    errorBuilder: (_, __, ___) => errorBuilder(),
  );
}
