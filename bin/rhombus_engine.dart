import 'dart:io';
import 'dart:convert';
import 'package:rhombus_engine/rhombus_engine.dart';

void main() {
  final engine = Engine();

  stdin
      .transform(const Utf8Decoder())
      .transform(const LineSplitter())
      .listen((line) {
    for (final response in engine.processCommand(line)) {
      if (response == 'quit') {
        exit(0);
      }
      print(response);
    }
  });
}
