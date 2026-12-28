import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Work that must run while the user is still signed in, just before
/// sign-out clears the token (e.g. deleting this device's push token on the
/// server). Hooks are best effort: a failure or timeout never blocks sign-out.
typedef SignOutHook = Future<void> Function();

class SignOutHooks {
  SignOutHooks({this.timeout = const Duration(seconds: 5)});

  final Duration timeout;
  final _hooks = <SignOutHook>[];

  void add(SignOutHook hook) => _hooks.add(hook);

  void remove(SignOutHook hook) => _hooks.remove(hook);

  Future<void> runAll() async {
    for (final hook in List<SignOutHook>.of(_hooks)) {
      try {
        await hook().timeout(timeout);
      } on Object {
        // Sign-out works offline; the hook's own fallback handles the rest.
      }
    }
  }
}

final signOutHooksProvider = Provider<SignOutHooks>((ref) => SignOutHooks());
