import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:jesselicious_mcp/jesselicious_mcp.dart';
import 'package:sync/sync.dart';
import 'package:test/test.dart';

final _now = DateTime(2026, 12, 4, 20);

Map<String, dynamic> _session(
  DateTime date,
  String name,
  List<Map<String, dynamic>> sets, {
  String muscle = 'chest',
}) => {
  'd': date.toIso8601String(),
  'dur': 3600,
  'n': 'Push',
  'sl': 4,
  'ex': [
    {'id': name.toLowerCase(), 'n': name, 'p': muscle, 's': sets},
  ],
};

Map<String, dynamic> _state({List<Map<String, dynamic>>? sessions, String units = 'kg'}) => {
  'units': units,
  'weekStart': DateTime.monday,
  'profile': {'name': 'Alex', 'sex': 'male', 'born': 1996, 'h': 180, 'w': 80, 'goal': 2},
  'bodyweight': [
    {'d': DateTime(2026, 11, 20).toIso8601String(), 'kg': 81.0},
    {'d': DateTime(2026, 12, 3).toIso8601String(), 'kg': 80.2},
  ],
  'sessions':
      sessions ??
      [
        _session(DateTime(2026, 12, 3, 18), 'Bench Press', [
          {'r': 10, 'w': 40, 'k': 1},
          {'r': 8, 'w': 80},
          {'r': 6, 'w': 85, 'e': 9},
        ]),
        _session(DateTime(2026, 12, 1, 18), 'Bench Press', [
          {'r': 8, 'w': 77.5},
        ]),
        _session(DateTime(2026, 11, 26, 18), 'Treadmill Run', [
          {'r': 0, 'w': 0, 't': 1800, 'km': 5.2},
        ], muscle: 'cardio'),
        _session(DateTime(2026, 11, 24, 18), 'Bench Press', [
          {'r': 5, 'w': 80},
        ]),
      ],
};

List<int> _zip(Map<String, dynamic> state) =>
    ZipEncoder().encode(Archive()..addFile(ArchiveFile.string('jesselicious.json', jsonEncode(state))));

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('jesselicious_mcp'));
  tearDown(() => directory.deleteSync(recursive: true));

  JesseliciousMcp server(DataSource source) => JesseliciousMcp(source, clock: () => _now);

  Future<String> call(JesseliciousMcp mcp, String tool, [Map<String, Object?> arguments = const {}]) async {
    final reply = await mcp.handle({
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'tools/call',
      'params': {'name': tool, 'arguments': arguments},
    });
    final result = reply!['result'] as Map;
    return ((result['content'] as List).single as Map)['text'] as String;
  }

  test('handshake answers with the requested version and lists only read-only tools', () async {
    final mcp = server(DataSource(SourceKind.state, '${directory.path}/state.json'));
    final init = await mcp.handle({
      'jsonrpc': '2.0',
      'id': 0,
      'method': 'initialize',
      'params': {'protocolVersion': '2025-03-26', 'capabilities': {}},
    });
    expect((init!['result'] as Map)['protocolVersion'], '2025-03-26');
    expect(await mcp.handle({'jsonrpc': '2.0', 'method': 'notifications/initialized'}), isNull);
    final reply = await mcp.handle({'jsonrpc': '2.0', 'id': 2, 'method': 'tools/list'});
    final listed = ((reply!['result'] as Map)['tools'] as List).cast<Map>();
    expect(listed.map((tool) => tool['name']), contains('list_workouts'));
    expect(listed.every((tool) => (tool['annotations'] as Map)['readOnlyHint'] == true), isTrue);
    final unknown = await mcp.handle({'jsonrpc': '2.0', 'id': 3, 'method': 'resources/list'});
    expect((unknown!['error'] as Map)['code'], -32601);
  });

  test('workouts, exercise history, records, weekly summaries, and weight read state', () async {
    File('${directory.path}/state.json').writeAsStringSync(jsonEncode(_state()));
    final mcp = server(DataSource(SourceKind.state, '${directory.path}/state.json'));
    expect(await call(mcp, 'get_overview'), contains('Age: 30'));
    expect(await call(mcp, 'get_overview'), contains('Body weight: 80.2 kg'));
    expect(await call(mcp, 'list_workouts'), contains('Bench Press: 10×40 (warm-up), 8×80, 6×85 @RPE 9'));
    expect(await call(mcp, 'list_workouts'), isNot(contains('Treadmill')));
    expect(await call(mcp, 'list_workouts', {'days': 30}), contains('Treadmill Run: 5.2 km in 30:00'));
    final history = await call(mcp, 'exercise_history', {'exercise': 'bench'});
    expect(history.split('\n'), hasLength(4));
    expect(history, contains('est. 1RM 102 kg'));
    expect(await call(mcp, 'personal_records'), startsWith('Bench Press: heaviest 6×85 kg'));
    expect(
      (await call(mcp, 'weekly_summary', {'weeks': 2})).split('\n').first,
      startsWith('Week of 2026-11-30 Mon'),
    );
    expect(await call(mcp, 'body_weight'), contains('Change: -0.8 kg'));
  });

  test('pounds are shown when the user selected pounds', () async {
    File('${directory.path}/state.json').writeAsStringSync(jsonEncode(_state(units: 'lb')));
    expect(
      await call(server(DataSource(SourceKind.state, '${directory.path}/state.json')), 'list_workouts'),
      contains('8×176.4'),
    );
  });

  test('the sync folder merges the newest Jesselicious backup from every device', () async {
    final phone = _state(
      sessions: [
        _session(DateTime(2026, 12, 3, 18), 'Bench Press', [
          {'r': 8, 'w': 80},
        ]),
      ],
    );
    final tablet = _state(
      sessions: [
        _session(DateTime(2026, 12, 2, 9), 'Squat', [
          {'r': 5, 'w': 100},
        ], muscle: 'quads'),
      ],
    );
    File(
      '${directory.path}/${syncName('abcdef', DateTime(2026, 12, 1, 10))}',
    ).writeAsBytesSync(_zip(_state(sessions: [])));
    File('${directory.path}/${syncName('abcdef', DateTime(2026, 12, 3, 20))}').writeAsBytesSync(_zip(phone));
    File('${directory.path}/${syncName('ghijkl', DateTime(2026, 12, 2, 10))}').writeAsBytesSync(_zip(tablet));
    final text = await call(server(DataSource(SourceKind.sync, directory.path)), 'list_workouts');
    expect(text, contains('Bench Press'));
    expect(text, contains('Squat'));
  });

  test('a missing source is a tool error instead of a server crash', () async {
    final reply = await server(DataSource(SourceKind.sync, '${directory.path}/missing')).handle({
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'tools/call',
      'params': {'name': 'get_overview'},
    });
    expect((reply!['result'] as Map)['isError'], isTrue);
    expect(((reply['result'] as Map)['content'] as List).single['text'], contains('No folder at'));
  });

  test('backup ZIP and line-oriented stdio requests are supported', () async {
    final file = File('${directory.path}/backup.zip')..writeAsBytesSync(_zip(_state()));
    final mcp = server(DataSource(SourceKind.backup, file.path));
    final lines = <String>[];
    final input = Stream.value(
      utf8.encode('${jsonEncode({'jsonrpc': '2.0', 'id': 7, 'method': 'ping'})}\nnot json\n'),
    );
    await mcp.serve(input, lines.add);
    expect(lines, hasLength(2));
    expect(jsonDecode(lines.first), {'jsonrpc': '2.0', 'id': 7, 'result': {}});
    expect((jsonDecode(lines.last) as Map)['error'], containsPair('code', -32700));
    expect(await call(mcp, 'personal_records'), contains('Bench Press'));
  });
}
