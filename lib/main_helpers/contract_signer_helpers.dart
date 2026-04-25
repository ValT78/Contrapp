import 'package:contrapp/main_helpers/contract_state.dart';

String normalizeContractSigner(String value) {
  return value
      .replaceAll('\r\n', ' ')
      .replaceAll('\n', ' ')
      .replaceAll('\r', ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
}

void ensureContractSignerSelection() {
  final currentSigner = normalizeContractSigner(
    variablesContrat['nomSignataire']?.toString() ?? '',
  );

  variablesContrat['nomSignataire'] = currentSigner.isNotEmpty
      ? currentSigner
      : _initialContractSignerSelection();
}

void selectContractSigner(String signer) {
  variablesContrat['nomSignataire'] = normalizeContractSigner(signer);
}

List<String> loadContractSigners(Map<String, dynamic> data) {
  if (!data.containsKey('contractSigners')) {
    return <String>[];
  }

  final rawSigners = data['contractSigners'];
  if (rawSigners is! List) {
    return <String>[];
  }

  final loadedSigners = <String>[];
  for (final rawSigner in rawSigners) {
    final normalizedSigner = normalizeContractSigner(rawSigner.toString());
    if (normalizedSigner.isNotEmpty &&
        !loadedSigners.contains(normalizedSigner)) {
      loadedSigners.add(normalizedSigner);
    }
  }

  return loadedSigners;
}

String _initialContractSignerSelection() {
  return contractSigners.isNotEmpty ? contractSigners.first : '';
}
