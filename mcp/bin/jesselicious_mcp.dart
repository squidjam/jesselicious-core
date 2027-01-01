import 'dart:io';

import 'package:jesselicious_mcp/jesselicious_mcp.dart';

const _usage = '''
Jesselicious MCP server (read-only, stdio)

Point it at one of these:
  --sync <folder>     the folder where the app writes its automatic backups (Syncthing or similar)
  --backup <file>     one Jesselicious backup .zip
  --state <file>      state.json from a self-hosted Jesselicious server (its data folder)
''';

void main(List<String> args) async {
  DataSource? source;
  for (var i = 0; i < args.length - 1; i++) {
    final kind = switch (args[i]) {
      '--sync' => SourceKind.sync,
      '--backup' => SourceKind.backup,
      '--state' => SourceKind.state,
      _ => null,
    };
    if (kind != null) source = DataSource(kind, args[i + 1]);
  }
  if (source == null) {
    stderr.write(_usage);
    exitCode = 64;
    return;
  }
  stderr.writeln('Jesselicious MCP reading ${source.label}');
  await JesseliciousMcp(source).serve(stdin, stdout.writeln);
}
