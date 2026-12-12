import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherInfo {
  final double temperature;
  final double windSpeed;
  final String description;

  const WeatherInfo({
    required this.temperature,
    required this.windSpeed,
    required this.description,
  });

  static String _labelFromCode(int code) {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rain';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Showers';
    return 'Thunderstorm';
  }

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>;
    final code = (current['weathercode'] as num?)?.toInt() ?? 0;
    return WeatherInfo(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      description: _labelFromCode(code),
    );
  }
}

class WeatherService {
  Future<WeatherInfo> fetchCurrentWeather({
    required double lat,
    required double lng,
  }) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&current_weather=true',
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Weather error (${response.statusCode})');
    }
    return WeatherInfo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}