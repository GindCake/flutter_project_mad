import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'models.dart';

class WeatherScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double? altitude;

  const WeatherScreen({
    super.key,
    this.latitude = 40.4523,
    this.longitude = -3.7261,
    this.altitude,
  });

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final String _baseUrl = "https://api.openweathermap.org/data/2.5/";
  final String _apiKey = "5b1569857a2b597cb0dfbe33eb23a72a";

  WeatherResponse? _currentWeather;
  ForecastResponse? _forecast;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  Future<void> _fetchWeatherData() async {
    setState(() => _isLoading = true);
    try {
      final weatherUrl = Uri.parse("${_baseUrl}weather?lat=${widget.latitude}&lon=${widget.longitude}&appid=$_apiKey&units=metric");
      final forecastUrl = Uri.parse("${_baseUrl}forecast?lat=${widget.latitude}&lon=${widget.longitude}&appid=$_apiKey&units=metric");

      final responses = await Future.wait([
        http.get(weatherUrl),
        http.get(forecastUrl),
      ]);

      if (responses[0].statusCode == 200 && responses[1].statusCode == 200) {
        setState(() {
          _currentWeather = WeatherResponse.fromJson(json.decode(responses[0].body));
          _forecast = ForecastResponse.fromJson(json.decode(responses[1].body));
          _isLoading = false;
        });
      } else {
        throw Exception("Failed to load weather data");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather"),
        backgroundColor: Colors.green,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _currentWeather == null
              ? const Center(child: Text("No data available"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(_currentWeather!.name, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                      Text(
                        "${_currentWeather!.main.temp.toStringAsFixed(1)}°C",
                        style: const TextStyle(fontSize: 48, color: Colors.green),
                      ),
                      Text(
                        _currentWeather!.weather[0].description.toUpperCase(),
                        style: const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      Image.network(
                        "https://openweathermap.org/img/wn/${_currentWeather!.weather[0].icon}@4x.png",
                        height: 100,
                      ),
                      const SizedBox(height: 10),
                      Text("Humidity: ${_currentWeather!.main.humidity}%"),
                      if (widget.altitude != null)
                        Text("Altitude: ${widget.altitude!.toStringAsFixed(2)} m"),
                      Text(
                        "Update: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.fromMillisecondsSinceEpoch(_currentWeather!.dt * 1000))}",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Divider(height: 40),
                      const Text("5-Day Forecast (Midday)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      if (_forecast != null) _buildForecastTable(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildForecastTable() {
    final dailyForecasts = _forecast!.list.where((item) => item.dtTxt.contains("12:00:00")).toList();

    return Table(
      border: TableBorder.symmetric(inside: const BorderSide(color: Colors.grey, width: 0.5)),
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
      },
      children: [
        const TableRow(
          children: [
            Padding(padding: EdgeInsets.all(8.0), child: Text("Date", style: TextStyle(fontWeight: FontWeight.bold))),
            Padding(padding: EdgeInsets.all(8.0), child: Text("Temp", style: TextStyle(fontWeight: FontWeight.bold))),
            Padding(padding: EdgeInsets.all(8.0), child: Text("Hum", style: TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
        ...dailyForecasts.map((item) => TableRow(
              children: [
                Padding(padding: const EdgeInsets.all(8.0), child: Text(item.dtTxt.substring(0, 10))),
                Padding(padding: const EdgeInsets.all(8.0), child: Text("${item.main.temp.toStringAsFixed(1)}°C")),
                Padding(padding: const EdgeInsets.all(8.0), child: Text("${item.main.humidity}%")),
              ],
            )),
      ],
    );
  }
}
