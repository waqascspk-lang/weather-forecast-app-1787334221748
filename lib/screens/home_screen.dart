import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_forecast_app/providers/weather_provider.dart';
import 'package:weather_forecast_app/widgets/current_weather_display.dart';
import 'package:weather_forecast_app/widgets/forecast_card.dart';
import 'package:weather_forecast_app/widgets/loading_indicator.dart';
import 'package:weather_forecast_app/widgets/error_message.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch weather for the default city on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherProvider>(context, listen: false).fetchCurrentCityWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Forecast'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search City',
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
        ],
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          if (weatherProvider.isLoading) {
            return const LoadingIndicator();
          }

          if (weatherProvider.errorMessage != null) {
            return ErrorMessage(
              message: weatherProvider.errorMessage!,
              onRetry: () {
                weatherProvider.fetchCurrentCityWeather();
              },
            );
          }

          if (weatherProvider.currentWeather == null) {
            return const Center(
              child: Text(
                'No weather data available. Please search for a city.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CurrentWeatherDisplay(weather: weatherProvider.currentWeather!),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 30, 20, 10),
                  child: Text(
                    '5-Day Forecast',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: weatherProvider.forecast.length,
                  itemBuilder: (context, index) {
                    final forecast = weatherProvider.forecast[index];
                    return ForecastCard(forecast: forecast);
                  },
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}