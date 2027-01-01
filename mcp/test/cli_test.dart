import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  final packageRoot = Directory.current.path.endsWith('${Platform.pathSeparator}mcp')
      ? Directory.current
      : Directory('${Directory.current.path}${Platform.pathSeparator}mcp');
  final entrypoint = '${packageRoot.path}${Platform.pathSeparator}bin${Platform.pathSeparator}jesselicious_mcp.dart';
  final request = '${jsonEncode({
    'jsonrpc': '2.0',
    'id': 1,
    'method': 'initialize',
    'params': {'protocolVersion': '2025-06-18'},
  })}\n';

  Future<ProcessResult> runCli(List<String> args) async {
    final process = await Process.start(
      Platform.resolvedExecutable,
      [entrypoint, ...args],
      workingDirectory: packageRoot.path,
      runInShell: false,
    );
    process.stdin.write(request);
    await process.stdin.close();
    final stdout = process.stdout.transform(utf8.decoder).join();
    final stderr = process.stderr.transform(utf8.decoder).join();
    return ProcessResult(process.pid, await process.exitCode, await stdout, await stderr);
  }

  test('accepts source --sync and local --sync-folder aliases but rejects ambiguity', () async {
    final sync = await runCli(['--sync', packageRoot.path]);
    expect(sync.exitCode, 0, reason: '${sync.stderr}');
    expect(sync.stdout, contains('"name":"jesselicious"'));

    final local = await runCli(['--sync-folder', packageRoot.path]);
    expect(local.exitCode, 0, reason: '${local.stderr}');
    expect(local.stdout, contains('"name":"jesselicious"'));

    final ambiguous = await runCli(['--sync', packageRoot.path, '--state', 'ignored.json']);
    expect(ambiguous.exitCode, 64);
    final duplicate = await runCli(['--sync', packageRoot.path, '--sync', packageRoot.path]);
    expect(duplicate.exitCode, 64);
  });
}