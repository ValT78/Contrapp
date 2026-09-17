import 'dart:async';

import 'package:contrapp/main_helpers/file_dialog_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    fileDialogOpenNotifier.value = false;
  });

  test('lock is active for the full asynchronous action', () async {
    final completer = Completer<String>();

    final result = runWithFileDialogLock(() => completer.future);

    expect(fileDialogOpenNotifier.value, isTrue);
    completer.complete('done');
    expect(await result, 'done');
    expect(fileDialogOpenNotifier.value, isFalse);
  });

  test('a concurrent action is ignored', () async {
    final completer = Completer<void>();
    var secondActionCalls = 0;
    final firstResult = runWithFileDialogLock(() => completer.future);

    final secondResult = await runWithFileDialogLock(() async {
      secondActionCalls++;
      return 'second';
    });

    expect(secondResult, isNull);
    expect(secondActionCalls, 0);
    completer.complete();
    await firstResult;
  });

  test('lock is released when the action throws', () async {
    await expectLater(
      runWithFileDialogLock<void>(() async => throw StateError('failure')),
      throwsStateError,
    );

    expect(fileDialogOpenNotifier.value, isFalse);
  });
}
