import 'dart:async';

enum AppEvent { reports, history, notifications, reminders }

/// Tiny event bus: repositories announce data changes, Cubits refresh.
/// Keeps Cubits decoupled (e.g. submitting a report refreshes the dashboard).
class AppEvents {
  final StreamController<AppEvent> _controller = StreamController<AppEvent>.broadcast();

  Stream<AppEvent> get stream => _controller.stream;

  void emit(AppEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  void dispose() => _controller.close();
}
