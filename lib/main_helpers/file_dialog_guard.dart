import 'package:flutter/foundation.dart';

final ValueNotifier<bool> fileDialogOpenNotifier = ValueNotifier<bool>(false);

Future<T?> runWithFileDialogLock<T>(Future<T?> Function() action) async {
  if (fileDialogOpenNotifier.value) {
    return null;
  }

  fileDialogOpenNotifier.value = true;
  try {
    return await action();
  } finally {
    fileDialogOpenNotifier.value = false;
  }
}
