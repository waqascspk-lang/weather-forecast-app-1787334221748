class Forecast {
  final DateTime date;
  final double temperature;
  final double tempMin;
  final double tempMax;
  final String condition;
  final String description;
  final String iconCode;
  final int humidity;

  Forecast({
    required this.date,
    required this.temperature,
    required this.tempMin,
    required this.tempMax,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.humidity,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final weatherData = json['weather'][0];
    return Forecast(
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      temperature: (json['main']['temp'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      condition: weatherData['main'] ?? 'Unknown',
      description: weatherData['description'] ?? '',
      iconCode: weatherData['icon'] ?? '',
      humidity: json['main']['humidity'] ?? 0,
    );
  }
}