import 'package:flutter/material.dart';

Widget buildPlatformImage({
  required String path,
  required BoxFit fit,
  required Widget Function() errorBuilder,
}) {
  return Image.network(
    path,
    fit: fit,
    errorBuilder: (_, __, ___) => errorBuilder(),
  );
}
