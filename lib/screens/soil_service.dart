import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';

class SoilService {
  Future<String> getSoilUpdate() async {
    final apiKey = dotenv.env['AGRO_API_KEY'];
    if (apiKey == null) {
      return 'Error: Agromonitoring API key missing';
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final lat = position.latitude;
    final lon = position.longitude;

    final response = await http.get(
      Uri.parse(
        'http://api.agromonitoring.com/agro/1.0/soil?lat=$lat&lon=$lon&appid=$apiKey',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final temp = data['t0']; // Soil temperature at 0cm
      final moisture = data['moisture'];
      return 'Soil update: Temperature: $temp°C, Moisture: $moisture%.';
    } else {
      return 'Error fetching soil data: Status ${response.statusCode}';
    }
  }
}
