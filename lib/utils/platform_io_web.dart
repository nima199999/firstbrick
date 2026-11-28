import 'dart:convert';

import 'package:web/web.dart' as web;

class Directory {
  final String path;

  Directory(this.path);
}

class File {
  final String path;

  File(this.path);

  String get _key => 'khesht:file:$path';

  Future<bool> exists() async => web.window.localStorage.getItem(_key) != null;

  Future<String> readAsString({Encoding encoding = utf8}) async {
    final value = web.window.localStorage.getItem(_key);
    if (value == null) throw StateError('File does not exist: $path');
    return value;
  }

  Future<File> writeAsString(
    String contents, {
    Encoding encoding = utf8,
    bool flush = false,
  }) async {
    web.window.localStorage.setItem(_key, contents);
    return this;
  }

  Future<List<int>> readAsBytes() async {
    final encoded = web.window.localStorage.getItem(_key);
    if (encoded == null) throw StateError('File does not exist: $path');
    return base64Decode(encoded);
  }

  Future<File> writeAsBytes(List<int> bytes, {bool flush = false}) async {
    web.window.localStorage.setItem(_key, base64Encode(bytes));
    return this;
  }

  Future<File> delete() async {
    web.window.localStorage.removeItem(_key);
    return this;
  }

  Future<File> copy(String newPath) async {
    final bytes = await readAsBytes();
    final target = File(newPath);
    await target.writeAsBytes(bytes);
    return target;
  }
}

Future<Directory> getApplicationDocumentsDirectory() async =>
    Directory('documents');

Future<Directory> getTemporaryDirectory() async => Directory('temporary');
