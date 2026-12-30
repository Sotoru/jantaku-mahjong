import 'dart:async';

/// One bidirectional message pipe (a WebSocket, or memory in solo and tests).
abstract interface class Link {
  Stream<String> get incoming;
  void send(String message);
  Future<void> close();
}

/// Two ends of an in-memory link; closing either end closes both.
(Link, Link) memoryLinks() {
  final a = StreamController<String>();
  final b = StreamController<String>();
  final closed = Completer<void>();
  Future<void> close() async {
    if (closed.isCompleted) return;
    closed.complete();
    await Future.wait([a.close(), b.close()]);
  }

  return (_MemoryLink(a.stream, b, close), _MemoryLink(b.stream, a, close));
}

class _MemoryLink implements Link {
  _MemoryLink(this.incoming, this._out, this._close);

  @override
  final Stream<String> incoming;
  final StreamController<String> _out;
  final Future<void> Function() _close;

  @override
  void send(String message) {
    if (!_out.isClosed) _out.add(message);
  }

  @override
  Future<void> close() => _close();
}
