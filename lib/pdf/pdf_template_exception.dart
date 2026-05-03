class PdfTemplateException implements Exception {
  const PdfTemplateException(
    this.message, {
    this.lineNumber,
    this.lineText,
    this.suggestions = const <String>[],
  });

  final String message;
  final int? lineNumber;
  final String? lineText;
  final List<String> suggestions;

  @override
  String toString() => message;
}
