import 'dart:io';

import 'package:jesselicious_mcp/jesselicious_mcp.dart';

Future<void> main(List<String> args) async {
  const sourceOptions = {'--state', '--backup', '--sync', '--sync-folder'};
  final values = <String, String>{};
  var sourceCount = 0;
  for (var i = 0; i < args.length; i++) {
    final option = args[i];
    if (!sourceOptions.contains(option)) continue;
    sourceCount++;
    if (i + 1 < args.length && !args[i + 1].startsWith('--')) {
      values[option] = args[++i];
    }
  }

  final state = values['--state'];
  final backup = values['--backup'];
  final folder = values['--sync-folder'] ?? values['--sync'];
  if (sourceCount != 1 || [state, backup, folder].whereType<String>().length != 1) {
    stderr.writeln(
      'Usage: dart run bin/jesselicious_mcp.dart (--state FILE | --backup ZIP | --sync DIR | --sync-folder DIR)',
    );
    exitCode = 64;
    return;
  }
  final source = state != null
      ? DataSource(SourceKind.state, state)
      : backup != null
      ? DataSource(SourceKind.backup, backup)
      : DataSource(SourceKind.sync, folder!);
  await JesseliciousMcp(source).serve(stdin, stdout.writeln);
}
