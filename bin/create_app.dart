import 'dart:io';

import 'package:meye/src/generator/create_app_command.dart';

Future<void> main(List<String> args) async {
  final cmd = CreateAppCommand();
  final exitCode = await cmd.run(args, stdout: stdout, stderr: stderr, stdin: stdin);
  // ignore: avoid_exit
  exit(exitCode);
}

