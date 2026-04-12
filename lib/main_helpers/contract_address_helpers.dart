import 'package:contrapp/main_helpers/contract_state.dart';

String normalizeContractorAddress(String value) {
  return value
      .replaceAll('\r\n', contractorAddressLineDelimiter)
      .replaceAll('\n', contractorAddressLineDelimiter)
      .replaceAll('\r', contractorAddressLineDelimiter)
      .split(contractorAddressLineDelimiter)
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join(' $contractorAddressLineDelimiter ');
}

String formatContractorAddressForContract(String value) {
  return normalizeContractorAddress(value)
      .split(contractorAddressLineDelimiter)
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join('\n\n');
}

String formatContractorAddressInline(String value) {
  return normalizeContractorAddress(value)
      .split(contractorAddressLineDelimiter)
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join(', ');
}

void ensureContractorAddressSelection() {
  final currentAddress = normalizeContractorAddress(
    variablesContrat['adressePrestataire']?.toString() ?? '',
  );

  variablesContrat['adressePrestataire'] = currentAddress.isNotEmpty
      ? currentAddress
      : _initialContractorAddressSelection();
}

void selectContractorAddress(String address) {
  variablesContrat['adressePrestataire'] = normalizeContractorAddress(address);
}

List<String> loadContractorAddresses(Map<String, dynamic> data) {
  if (!data.containsKey('contractorAddresses')) {
    return <String>[];
  }

  final rawAddresses = data['contractorAddresses'];
  if (rawAddresses is! List) {
    return <String>[];
  }

  final loadedAddresses = <String>[];
  for (final rawAddress in rawAddresses) {
    final normalizedAddress = normalizeContractorAddress(rawAddress.toString());
    if (normalizedAddress.isNotEmpty &&
        !loadedAddresses.contains(normalizedAddress)) {
      loadedAddresses.add(normalizedAddress);
    }
  }

  return loadedAddresses;
}

String _initialContractorAddressSelection() {
  return contractorAddresses.isNotEmpty ? contractorAddresses.first : '';
}
