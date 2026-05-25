import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  // SUA CHAVE API DO OPENWEATHER
  static const String apiKey = 'e386b244358d450579ab8ae33f546fc6';
  
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<Weather> fetchWeather(String cityName) async {
    try {
      // Monta a URL da requisição
      final url = Uri.parse(
        '$baseUrl?q=$cityName&appid=$apiKey&units=metric&lang=pt_br',
      );

      // Faz a requisição HTTP
      final response = await http.get(url);

      // Verifica se a requisição foi bem sucedida
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Weather.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Cidade não encontrada. Verifique o nome digitado.');
      } else if (response.statusCode == 401) {
        throw Exception('Chave API inválida. Verifique sua chave.');
      } else {
        throw Exception('Erro ao carregar dados. Tente novamente.');
      }
    } on SocketException {
      throw Exception('Sem conexão com a internet. Verifique sua rede.');
    } on HttpException {
      throw Exception('Erro na conexão. Tente novamente.');
    } catch (e) {
      if (e.toString().contains('Exception')) {
        rethrow;
      }
      throw Exception('Erro inesperado: ${e.toString()}');
    }
  }
}