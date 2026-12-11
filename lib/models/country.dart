class Country {
  final String name;
  final String code;
  final String flagUrl;
  final List<String> capitals;
  final String region;
  final int population;
  final List<String> currencies;
  final List<double> coordinates;
  final double? areaKm2;

  const Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    required this.capitals,
    required this.region,
    required this.population,
    required this.currencies,
    required this.coordinates,
    this.areaKm2,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final names = json['names'] as Map<String, dynamic>?;
    final codes = json['codes'] as Map<String, dynamic>?;
    final flag = json['flag'] as Map<String, dynamic>?;
    final area = json['area'] as Map<String, dynamic>?;

    final rawCapitals = json['capitals'];
    final capitalsList = rawCapitals is List
        ? rawCapitals.map((e) => e.toString()).toList()
        : <String>[];

    final rawCurrencies = json['currencies'];
    final currencyList = <String>[];
    if (rawCurrencies is List) {
      for (final item in rawCurrencies) {
        if (item is Map<String, dynamic>) {
          final cName = item['name'] ?? item['code'];
          if (cName != null) currencyList.add(cName.toString());
        } else if (item != null) {
          currencyList.add(item.toString());
        }
      }
    } else if (rawCurrencies is Map<String, dynamic>) {
      for (final entry in rawCurrencies.values) {
        if (entry is Map<String, dynamic> && entry['name'] != null) {
          currencyList.add(entry['name'].toString());
        } else if (entry != null) {
          currencyList.add(entry.toString());
        }
      }
    }

    final rawCoords = json['coordinates'];
    final coordsList = rawCoords is List
        ? rawCoords
        .map((e) => e is num ? e.toDouble() : double.tryParse(e.toString()))
        .whereType<double>()
        .toList()
        : <double>[];

    final rawPop = json['population'];
    final popValue = rawPop is int
        ? rawPop
        : rawPop is num
        ? rawPop.toInt()
        : int.tryParse(rawPop?.toString() ?? '') ?? 0;

    final rawArea = area?['kilometers'];
    final areaValue = rawArea is num
        ? rawArea.toDouble()
        : double.tryParse(rawArea?.toString() ?? '');

    return Country(
      name: names?['common']?.toString() ?? 'Unknown',
      code: codes?['alpha_2']?.toString() ?? '',
      flagUrl: flag?['url_png']?.toString() ?? '',
      capitals: capitalsList,
      region: json['region']?.toString() ?? 'Unknown',
      population: popValue,
      currencies: currencyList,
      coordinates: coordsList,
      areaKm2: areaValue,
    );
  }
}