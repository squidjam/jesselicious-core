part of 'fit_state.dart';

mixin RouteLibraryState on FitCore {
  final List<SavedRoute> savedRoutes = [];
  String? viewedSavedRouteId;
  int _savedRouteSequence = 0;

  SavedRoute? savedRoute(String id) => savedRoutes.where((route) => route.id == id).firstOrNull;

  List<LoggedSession> get routeSessions => [
    for (final session in sessions.reversed)
      if (session.route != null) session,
  ];

  List<LoggedSession> get routeAttachCandidates => [
    for (final session in sessions.reversed)
      if (canAttachRouteTo(session)) session,
  ];

  bool canAttachRouteTo(LoggedSession session) =>
      sessions.contains(session) &&
      session.exercises.any((exercise) => exercise.sets.any((set) => (set.km ?? 0) > 0));

  List<SavedRoute> addImportedRoutes(Iterable<ImportedRoute> imported) {
    final added = <SavedRoute>[];
    for (final route in imported) {
      if (route.track.points.length < 2 || route.track.length <= 0) continue;
      final saved = SavedRoute(
        id: _newSavedRouteId(),
        name: route.name.trim().isEmpty ? 'Route' : route.name.trim(),
        activityType: route.activityType,
        recordedAt: route.recordedAt,
        durationSec: route.durationSec,
        track: route.track,
      );
      savedRoutes.insert(0, saved);
      added.add(saved);
    }
    if (added.isNotEmpty) {
      _persist();
      notifyListeners();
    }
    return added;
  }

  String _newSavedRouteId() {
    String id;
    do {
      id = 'route-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${_savedRouteSequence++}';
    } while (savedRoutes.any((route) => route.id == id));
    return id;
  }

  void openSavedRoute(String id) {
    if (savedRoute(id) == null) return;
    viewedSavedRouteId = id;
    pushRoute('route-detail');
  }

  void goRoutes() => pushRoute('routes');

  bool renameSavedRoute(String id, String name) {
    final route = savedRoute(id);
    final clean = name.trim();
    if (route == null || clean.isEmpty || clean == route.name) return false;
    final index = savedRoutes.indexOf(route);
    savedRoutes[index] = SavedRoute(
      id: route.id,
      name: clean,
      activityType: route.activityType,
      recordedAt: route.recordedAt,
      durationSec: route.durationSec,
      track: route.track,
    );
    _persist();
    notifyListeners();
    return true;
  }

  bool deleteSavedRoute(String id) {
    final index = savedRoutes.indexWhere((route) => route.id == id);
    if (index < 0) return false;
    savedRoutes.removeAt(index);
    _persist();
    notifyListeners();
    return true;
  }

  bool attachRouteToSession(SavedRoute route, LoggedSession session, {bool replace = false}) {
    final saved = savedRoute(route.id);
    if (saved == null || !canAttachRouteTo(session) || (session.route != null && !replace)) return false;
    session.route = saved.track;
    _persist();
    notifyListeners();
    return true;
  }

  bool detachRouteFromSession(LoggedSession session) {
    if (!sessions.contains(session) || session.route == null) return false;
    session.route = null;
    _persist();
    notifyListeners();
    return true;
  }
}
