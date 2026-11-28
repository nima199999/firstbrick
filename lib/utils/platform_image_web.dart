import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:khesht/utils/platform_io.dart';

Widget platformImage(String path, {BoxFit? fit}) {
  return FutureBuilder<List<int>>(
    future: File(path).readAsBytes(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return Image.memory(
        Uint8List.fromList(snapshot.data!),
        fit: fit,
        errorBuilder: (_, error, _) => Text('نمایش تصویر انجام نشد: $error'),
      );
    },
  );
}
