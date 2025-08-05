import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const apiKey = '01c6843d413296438518272f67aae248';

  static Future<Map<String, dynamic>?> fetchWeather(String city) async {
    final url =
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }
}
