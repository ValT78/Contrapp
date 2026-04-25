import 'package:contrapp/main_helpers/contract_state.dart';

String normalizeContractDuration(String value) {
  return value
      .replaceAll('\r\n', ' ')
      .replaceAll('\n', ' ')
      .replaceAll('\r', ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
}

void ensureContractDurationSelection() {
  final currentDuration = normalizeContractDuration(
    variablesContrat['dureeContrat']?.toString() ?? '',
  );

  variablesContrat['dureeContrat'] = currentDuration.isNotEmpty
      ? currentDuration
      : _initialContractDurationSelection();
}

void selectContractDuration(String duration) {
  variablesContrat['dureeContrat'] = normalizeContractDuration(duration);
}

List<String> loadContractDurations(Map<String, dynamic> data) {
  if (!data.containsKey('contractDurations')) {
    return <String>[];
  }

  final rawDurations = data['contractDurations'];
  if (rawDurations is! List) {
    return <String>[];
  }

  final loadedDurations = <String>[];
  for (final rawDuration in rawDurations) {
    final normalizedDuration = normalizeContractDuration(
      rawDuration.toString(),
    );
    if (normalizedDuration.isNotEmpty &&
        !loadedDurations.contains(normalizedDuration)) {
      loadedDurations.add(normalizedDuration);
    }
  }

  return loadedDurations;
}

String _initialContractDurationSelection() {
  return contractDurations.isNotEmpty ? contractDurations.first : '';
}
