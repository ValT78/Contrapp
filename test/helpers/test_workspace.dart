import 'dart:io';

Future<Directory> createTestWorkspace(String name) async {
  final baseDirectory = Directory(
    'build${Platform.pathSeparator}test_workspaces',
  ).absolute;
  await baseDirectory.create(recursive: true);

  final directory = Directory(
    '${baseDirectory.path}${Platform.pathSeparator}'
    '${name}_${DateTime.now().microsecondsSinceEpoch}',
  );
  await directory.create(recursive: true);
  return directory;
}

Future<T> inTestWorkspace<T>(
  String name,
  Future<T> Function(Directory directory) action,
) async {
  final originalDirectory = Directory.current;
  final testDirectory = await createTestWorkspace(name);

  try {
    Directory.current = testDirectory;
    return await action(testDirectory);
  } finally {
    Directory.current = originalDirectory;
    if (await testDirectory.exists()) {
      await testDirectory.delete(recursive: true);
    }
  }
}
