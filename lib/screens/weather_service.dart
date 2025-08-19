import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';

class WeatherService {
  Future<String> getWeatherUpdate() async {
    final apiKey = dotenv.env['OPEN_WEATHER_API_KEY'];
    if (apiKey == null) {
      return 'Error: OpenWeatherMap API key missing';
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final lat = position.latitude;
    final lon = position.longitude;

    final response = await http.get(
      Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final temp = data['main']['temp'];
      final humidity = data['main']['humidity'];
      final description = data['weather'][0]['description'];
      return 'Current weather: $description, Temperature: $temp°C, Humidity: $humidity%.';
    } else {
      return 'Error fetching weather: Status ${response.statusCode}';
    }
  }
}
