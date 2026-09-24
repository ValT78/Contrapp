double _readDouble(dynamic rawValue, {double defaultValue = 0.0}) {
  if (rawValue is num) {
    return rawValue.toDouble().clamp(0, double.infinity).toDouble();
  }

  if (rawValue is String) {
    final normalized = rawValue.replaceAll(',', '.').trim();
    return (double.tryParse(normalized) ?? defaultValue)
        .clamp(0, double.infinity)
        .toDouble();
  }

  return defaultValue;
}

double? _readNullableDouble(dynamic rawValue) {
  if (rawValue == null) {
    return null;
  }

  if (rawValue is String && rawValue.trim().isEmpty) {
    return null;
  }

  return _readDouble(rawValue);
}

double _roundMoney(double value) {
  return double.parse(value.toStringAsFixed(2));
}

class ContractComplement {
  ContractComplement({
    List<ComplementService>? services,
    ComplementOption? option1,
    ComplementOption? option2,
    ComplementOption? option3,
  })  : services = services ?? <ComplementService>[],
        option1 = option1 ?? ComplementOption.option1(),
        option2 = option2 ?? ComplementOption.option2(),
        option3 = option3 ?? ComplementOption.option3();

  final List<ComplementService> services;
  final ComplementOption option1;
  final ComplementOption option2;
  final ComplementOption option3;

  factory ContractComplement.fromJson(
    dynamic json, {
    double legacyTvaRate = 20.0,
  }) {
    if (json is! Map) {
      return ContractComplement();
    }

    final rawServices = json['services'];
    final services = <ComplementService>[];
    if (rawServices is List) {
      for (final rawService in rawServices) {
        services.add(ComplementService.fromJson(rawService));
      }
    }

    return ContractComplement(
      services: services,
      option1: ComplementOption.fromJson(
        json['option1'],
        fallbackTitle: 'Essentiel',
        fallbackCoefficient: 100.0,
        legacyTvaRate: legacyTvaRate,
      ),
      option2: ComplementOption.fromJson(
        json['option2'],
        fallbackTitle: 'Priorité',
        fallbackCoefficient: 100.0,
        legacyTvaRate: legacyTvaRate,
      ),
      option3: ComplementOption.fromJson(
        json['option3'],
        fallbackTitle: 'Performance',
        fallbackCoefficient: 100.0,
        legacyTvaRate: legacyTvaRate,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'services': services.map((service) => service.toJson()).toList(),
      'option1': option1.toJson(),
      'option2': option2.toJson(),
      'option3': option3.toJson(),
    };
  }

  void addService() {
    services.add(ComplementService());
  }

  void removeService(ComplementService service) {
    services.remove(service);
  }

  List<ComplementService> get displayableServices {
    return services
        .where((service) => service.hasDisplayableContent)
        .toList(growable: false);
  }
}

class ComplementService {
  ComplementService({
    this.name = '',
    double priceHt = 0.0,
  }) : _priceHt = priceHt.clamp(0, double.infinity).toDouble();

  String name;
  double _priceHt;

  double get priceHt => _priceHt;

  set priceHt(double value) {
    _priceHt = value.clamp(0, double.infinity).toDouble();
  }

  factory ComplementService.fromJson(dynamic json) {
    if (json is! Map) {
      return ComplementService();
    }

    return ComplementService(
      name: json['name']?.toString() ?? '',
      priceHt: _readDouble(json['priceHt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'priceHt': priceHt,
    };
  }

  bool get hasDisplayableContent {
    return name.trim().isNotEmpty || priceHt != 0;
  }
}

class ComplementOption {
  ComplementOption({
    required this.title,
    double coefficient = 100.0,
    double? actualSinglePriceHt,
    double? actualMonthlyPriceHt,
  })  : _coefficient = coefficient.clamp(0, double.infinity).toDouble(),
        _actualSinglePriceHt =
            actualSinglePriceHt?.clamp(0, double.infinity).toDouble(),
        _actualMonthlyPriceHt =
            actualMonthlyPriceHt?.clamp(0, double.infinity).toDouble();

  String title;
  double _coefficient;
  double? _actualSinglePriceHt;
  double? _actualMonthlyPriceHt;

  double get coefficient => _coefficient;

  set coefficient(double value) {
    _coefficient = value.clamp(0, double.infinity).toDouble();
  }

  double? get actualSinglePriceHt => _actualSinglePriceHt;

  set actualSinglePriceHt(double? value) {
    _actualSinglePriceHt = value?.clamp(0, double.infinity).toDouble();
  }

  double? get actualMonthlyPriceHt => _actualMonthlyPriceHt;

  set actualMonthlyPriceHt(double? value) {
    _actualMonthlyPriceHt = value?.clamp(0, double.infinity).toDouble();
  }

  factory ComplementOption.option1() {
    return ComplementOption(title: 'Essentiel', coefficient: 100.0);
  }

  factory ComplementOption.option2() {
    return ComplementOption(title: 'Priorité', coefficient: 100.0);
  }

  factory ComplementOption.option3() {
    return ComplementOption(title: 'Performance', coefficient: 100.0);
  }

  factory ComplementOption.fromJson(
    dynamic json, {
    required String fallbackTitle,
    required double fallbackCoefficient,
    double legacyTvaRate = 20.0,
  }) {
    if (json is! Map) {
      return ComplementOption(
        title: fallbackTitle,
        coefficient: fallbackCoefficient,
      );
    }

    // Les premières versions sauvegardaient les prix réels en TTC. Lors de la
    // lecture, on les convertit une seule fois en HT avec la TVA du contrat.
    final tvaFactor = 1 + legacyTvaRate.clamp(0, double.infinity) / 100;
    final legacySinglePriceTtc =
        _readNullableDouble(json['actualSinglePriceTtc']);
    final legacyMonthlyPriceTtc =
        _readNullableDouble(json['actualMonthlyPriceTtc']);

    return ComplementOption(
      title: json['title']?.toString() ?? fallbackTitle,
      coefficient: _readDouble(
        json['coefficient'],
        defaultValue: fallbackCoefficient,
      ),
      actualSinglePriceHt: json.containsKey('actualSinglePriceHt')
          ? _readNullableDouble(json['actualSinglePriceHt'])
          : legacySinglePriceTtc == null
              ? null
              : _roundMoney(legacySinglePriceTtc / tvaFactor),
      actualMonthlyPriceHt: json.containsKey('actualMonthlyPriceHt')
          ? _readNullableDouble(json['actualMonthlyPriceHt'])
          : legacyMonthlyPriceTtc == null
              ? null
              : _roundMoney(legacyMonthlyPriceTtc / tvaFactor),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'coefficient': coefficient,
      'actualSinglePriceHt': actualSinglePriceHt,
      'actualMonthlyPriceHt': actualMonthlyPriceHt,
    };
  }
}
