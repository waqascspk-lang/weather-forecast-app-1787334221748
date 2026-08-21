import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/weather.dart';
import '../models/forecast.dart';

class WeatherService {
  static const String _apiKey = 'YOUR_API_KEY_HERE'; // Replace with actual OpenWeatherMap API key
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> fetchCurrentWeather(String city) async {
    final url = Uri.parse('$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric');
    
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('City not found. Please try again.');
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }

  Future<List<Forecast>> fetchForecast(String city) async {
    final url = Uri.parse('$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['list'];
        
        // The 5-day forecast API returns data every 3 hours. 
        // We filter to get one forecast per day (approximately every 8th entry).
        return list
            .where((item) => (item['dt_txt'] as String).contains('12:00:00'))
            .map((item) => Forecast.fromJson(item))
            .toList();
      } else if (response.statusCode == 404) {
        throw Exception('City not found. Please try again.');
      } else {
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }
}