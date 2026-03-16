import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/weather_data.dart';

class WeatherService {
  static String? customApiUrl;
  
  static String get apiUrl {
    if (customApiUrl != null) {
      return 'http://$customApiUrl/api/weather';
    }
    // Якщо використовується adb reverse, localhost працює на Android
    return 'http://localhost:3000/api/weather';
  }

  Future<Map<String, List<WeatherData>>> fetchWeather() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final List<WeatherData> allWeatherData = 
            jsonData.map((item) => WeatherData.fromJson(item)).toList();

        Map<String, List<WeatherData>> groupedData = {};
        
        for (var weather in allWeatherData) {
          if (!groupedData.containsKey(weather.location)) {
            groupedData[weather.location] = [];
          }
          groupedData[weather.location]!.add(weather);
        }

        for (var entry in groupedData.entries) {
          entry.value.sort((a, b) {
            if (a.isCurrent && !b.isCurrent) return -1;
            if (!a.isCurrent && b.isCurrent) return 1;
            return 0;
          });
        }

        return groupedData;
      } else {
        throw Exception('Не вдалося завантажити дані. Статус: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Помилка з\'єднання: $e');
    }
  }
}
