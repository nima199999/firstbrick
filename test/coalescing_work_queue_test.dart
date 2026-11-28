import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/utils/coalescing_work_queue.dart';

void main() {
  test('a burst of duplicates runs once', () async {
    final calls = <String>[];
    final queue = CoalescingWorkQueue<void>((key, _) async {
      calls.add(key);
    }, delay: const Duration(milliseconds: 1));
    addTearDown(queue.close);
    await Future.wait(List.generate(100, (_) => queue.request('person')));
    expect(calls, ['person']);
  });

  test(
    'concurrent keys serialize; changes during a run require fresh data',
    () async {
      final gates = [Completer<void>(), Completer<void>()];
      final started = [Completer<void>(), Completer<void>()];
      final values = <int?>[];
      var active = 0;
      var maxActive = 0;
      final queue = CoalescingWorkQueue<int>((key, value) async {
        active++;
        if (active > maxActive) maxActive = active;
        final index = values.length;
        values.add(value);
        if (index < 2) {
          started[index].complete();
          await gates[index].future;
        }
        active--;
      }, delay: Duration.zero);
      addTearDown(queue.close);
      final initial = queue.request('a', value: 1, immediate: true);
      await started[0].future;
      var finished = false;
      final latest = queue.request('a', value: 2, immediate: true).then((_) {
        finished = true;
      });
      final other = queue.request('b', value: 3);
      gates[0].complete();
      await started[1].future;
      expect(finished, false);
      gates[1].complete();
      await Future.wait([initial, latest, other]);
      expect(values, [1, 3, 2]);
      expect(maxActive, 1);
    },
  );

  test(
    'explicit refresh invalidates a preloaded snapshot and takes priority',
    () async {
      final calls = <String>[];
      final queue = CoalescingWorkQueue<int>((key, value) async {
        calls.add('$key:$value');
      });
      addTearDown(queue.close);
      final a = queue.request('a', value: 1);
      final b = queue.request('b', value: 2);
      final explicit = queue.request('b', immediate: true);
      await Future.wait([a, b, explicit]);
      expect(calls, ['b:null', 'a:1']);
    },
  );

  test(
    'an error reaches callers and does not block the next key or retry',
    () async {
      var failed = false;
      final calls = <String>[];
      final queue = CoalescingWorkQueue<void>((key, _) async {
        calls.add(key);
        if (key == 'a' && !failed) {
          failed = true;
          throw StateError('test');
        }
      }, delay: Duration.zero);
      addTearDown(queue.close);
      final first = expectLater(queue.request('a'), throwsStateError);
      final other = queue.request('b');
      await Future.wait([first, other]);
      await queue.request('a', immediate: true);
      expect(calls, ['a', 'b', 'a']);
    },
  );

  test('closing cancels queued work and trailing reruns', () async {
    final gate = Completer<void>();
    final calls = <String>[];
    final queue = CoalescingWorkQueue<void>((key, _) async {
      calls.add(key);
      await gate.future;
    });
    final active = queue.request('a', immediate: true);
    final trailing = queue.request('a');
    final pending = queue.request('b');
    queue.close();
    gate.complete();
    await Future.wait([active, trailing, pending, queue.request('c')]);
    expect(calls, ['a']);
  });
}
