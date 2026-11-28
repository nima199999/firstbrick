import 'dart:async';
import 'dart:collection';

/// Serializes expensive work and merges requests for the same key.
/// A request made during a run requires one fresh run before callers complete.
class CoalescingWorkQueue<T> {
  CoalescingWorkQueue(
    this._run, {
    this.delay = const Duration(milliseconds: 200),
  });

  final Future<void> Function(String key, T? value) _run;
  final Duration delay;
  final _jobs = <String, _Job<T>>{};
  final _pending = Queue<String>();
  Timer? _timer;
  bool _draining = false;
  bool _closed = false;

  Future<void> request(String key, {T? value, bool immediate = false}) {
    if (_closed) return Future<void>.value();
    final job = _jobs.putIfAbsent(key, () {
      _pending.add(key);
      return _Job<T>(value);
    });
    job.value = value;
    if (job.running) job.dirty = true;
    if (immediate && !job.running) {
      _pending.remove(key);
      _pending.addFirst(key);
    }
    if (!_draining) {
      if (immediate) {
        _timer?.cancel();
        _timer = null;
        unawaited(_drain());
      } else {
        _timer ??= Timer(delay, () {
          _timer = null;
          unawaited(_drain());
        });
      }
    }
    return job.done.future;
  }

  Future<void> _drain() async {
    _draining = true;
    try {
      while (!_closed && _pending.isNotEmpty) {
        final key = _pending.removeFirst();
        final job = _jobs[key]!;
        job.running = true;
        job.dirty = false;
        try {
          await _run(key, job.value);
          job.running = false;
          if (job.dirty && !_closed) {
            _pending.add(key);
          } else {
            _jobs.remove(key);
            job.done.complete();
          }
        } catch (error, stack) {
          _jobs.remove(key);
          job.done.completeError(error, stack);
        }
        // Let queued input and frame callbacks run between people.
        await Future<void>.delayed(Duration.zero);
      }
    } finally {
      _draining = false;
    }
  }

  void close() {
    _closed = true;
    _timer?.cancel();
    _timer = null;
    _pending.clear();
    _jobs.removeWhere((_, job) {
      if (job.running) return false;
      job.done.complete();
      return true;
    });
  }
}

class _Job<T> {
  _Job(this.value);
  T? value;
  bool running = false;
  bool dirty = false;
  final done = Completer<void>();
}
