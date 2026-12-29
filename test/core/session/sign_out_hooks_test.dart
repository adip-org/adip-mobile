import 'package:adip_mobile/core/session/sign_out_hooks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('runs every hook in order, even after one fails', () async {
    final hooks = SignOutHooks();
    final ran = <String>[];
    hooks
      ..add(() async => ran.add('a'))
      ..add(() async => throw StateError('offline'))
      ..add(() async => ran.add('c'));
    await hooks.runAll();
    expect(ran, ['a', 'c']);
  });

  test('a slow hook times out instead of blocking sign-out', () async {
    final hooks = SignOutHooks(timeout: const Duration(milliseconds: 10))
      ..add(() => Future<void>.delayed(const Duration(seconds: 5)));
    final watch = Stopwatch()..start();
    await hooks.runAll();
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('a removed hook no longer runs', () async {
    final hooks = SignOutHooks();
    var calls = 0;
    Future<void> hook() async => calls++;
    hooks
      ..add(hook)
      ..remove(hook);
    await hooks.runAll();
    expect(calls, 0);
  });
}
