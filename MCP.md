# Read-only MCP server

Jesselicious includes a Model Context Protocol (MCP) server for read-only access to a training log. It uses standard input/output; it does not start a network listener or expose tools that modify data. The server reads from the configured file or folder, so its view is only as current as the last state or backup written there.

## Requirements and setup

The separate `mcp/` Dart package requires Dart SDK `^3.11.5`. From the project root:

```sh
cd mcp
dart pub get
dart run bin/jesselicious_mcp.dart --sync-folder "/absolute/path/to/backup-folder"
```

Configure your MCP client to launch `dart` with working directory `mcp/` and arguments `run`, `bin/jesselicious_mcp.dart`, followed by exactly one source option and its path. The source options are:

- `--state FILE`: read a raw Jesselicious state JSON file.
- `--backup ZIP`: read a ZIP backup containing `jesselicious.json` or `gymmane.json`.
- `--sync-folder DIR`: merge the newest per-device backups in an automatic-backup folder; if no per-device backups are found, use the newest recognized sync ZIP.
- `--sync DIR`: alias for `--sync-folder DIR`.

Use an absolute path that the MCP process can read. The server reports source errors as tool errors rather than writing to the source.

## Available tools

All tools are annotated read-only:

- `get_overview`: profile, weekly goal, recent workouts, streak, and last workout.
- `list_workouts`: recent sessions, with optional day range and result limit.
- `exercise_history`: sessions for an exercise name, with optional result limit.
- `personal_records`: heaviest set and estimated one-rep max per exercise.
- `weekly_summary`: weekly workout, duration, set, volume, and muscle summaries.
- `body_weight`: recent body-weight entries and change.

Weights use the units selected in the app. Results reflect the configured source at query time; there is no live connection to the phone app.

## Privacy

The server reads the chosen local files and writes MCP responses to standard output. It does not provide write tools or send data to a remote service itself. An MCP client may relay returned training data to its connected model or service, so review that client's data-handling settings before connecting it.
