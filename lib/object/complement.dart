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

  factory ContractComplement.fromJson(dynamic json) {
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
      ),
      option2: ComplementOption.fromJson(
        json['option2'],
        fallbackTitle: 'Priorité',
        fallbackCoefficient: 100.0,
      ),
      option3: ComplementOption.fromJson(
        json['option3'],
        fallbackTitle: 'Performance',
        fallbackCoefficient: 100.0,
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
    double? actualSinglePriceTtc,
    double? actualMonthlyPriceTtc,
  })  : _coefficient = coefficient.clamp(0, double.infinity).toDouble(),
        _actualSinglePriceTtc =
            actualSinglePriceTtc?.clamp(0, double.infinity).toDouble(),
        _actualMonthlyPriceTtc =
            actualMonthlyPriceTtc?.clamp(0, double.infinity).toDouble();

  String title;
  double _coefficient;
  double? _actualSinglePriceTtc;
  double? _actualMonthlyPriceTtc;

  double get coefficient => _coefficient;

  set coefficient(double value) {
    _coefficient = value.clamp(0, double.infinity).toDouble();
  }

  double? get actualSinglePriceTtc => _actualSinglePriceTtc;

  set actualSinglePriceTtc(double? value) {
    _actualSinglePriceTtc = value?.clamp(0, double.infinity).toDouble();
  }

  double? get actualMonthlyPriceTtc => _actualMonthlyPriceTtc;

  set actualMonthlyPriceTtc(double? value) {
    _actualMonthlyPriceTtc = value?.clamp(0, double.infinity).toDouble();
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
  }) {
    if (json is! Map) {
      return ComplementOption(
        title: fallbackTitle,
        coefficient: fallbackCoefficient,
      );
    }

    return ComplementOption(
      title: json['title']?.toString() ?? fallbackTitle,
      coefficient: _readDouble(
        json['coefficient'],
        defaultValue: fallbackCoefficient,
      ),
      actualSinglePriceTtc: _readNullableDouble(json['actualSinglePriceTtc']),
      actualMonthlyPriceTtc: _readNullableDouble(json['actualMonthlyPriceTtc']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'coefficient': coefficient,
      'actualSinglePriceTtc': actualSinglePriceTtc,
      'actualMonthlyPriceTtc': actualMonthlyPriceTtc,
    };
  }
}
