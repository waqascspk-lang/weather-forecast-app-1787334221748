import 'package:flutter/material.dart';
import 'package:weather_forecast_app/models/weather.dart';
import 'package:weather_forecast_app/models/forecast.dart';
import 'package:weather_forecast_app/services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  Weather? _currentWeather;
  List<Forecast> _forecast = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCity = 'London';

  Weather? get currentWeather => _currentWeather;
  List<Forecast> get forecast => _forecast;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCity => _selectedCity;

  Future<void> fetchWeather(String city) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedCity = city;
    notifyListeners();

    try {
      // Fetch both current weather and forecast concurrently
      final results = await Future.wait([
        _weatherService.fetchCurrentWeather(city),
        _weatherService.fetchForecast(city),
      ]);

      _currentWeather = results[0] as Weather;
      _forecast = results[1] as List<Forecast>;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _currentWeather = null;
      _forecast = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCurrentCityWeather() async {
    await fetchWeather(_selectedCity);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}