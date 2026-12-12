import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';

class CountryService {
  static const String _apiKey = String.fromEnvironment(
    'RC_API_KEY',
    defaultValue: 'rc_live_3a70368498e24281a542a3cce4781d31',
  );
  static const String _baseUrl = 'https://api.restcountries.com/countries/v5';
  static const String _fields =
      'names.common,codes.alpha_2,flag.url_png,capitals,region,population,currencies,coordinates,area.kilometers';

  Future<List<Country>> fetchAllCountries({int limit = 100}) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'Missing RC_API_KEY. Run Flutter with --dart-define=RC_API_KEY=rc_live_3a70368498e24281a542a3cce4781d31',
      );
    }

    final List<Country> allCountries = [];
    int offset = 0;
    bool hasMore = true;

    while (hasMore) {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'limit': limit.toString(),
          'offset': offset.toString(),
          'response_fields': _fields,
          'api-key': _apiKey,
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'REST Countries request failed (${response.statusCode}): ${response.body}',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
      final objects = data['objects'] as List<dynamic>? ?? <dynamic>[];
      final meta = data['meta'] as Map<String, dynamic>?;

      for (final item in objects) {
        if (item is Map<String, dynamic>) {
          allCountries.add(Country.fromJson(item));
        }
      }

      hasMore = meta?['more'] == true;
      offset += limit;
    }

    return allCountries;
  }
}