class Weather {
  final String cityName;
  final double temperature;
  final int humidity;
  final String description;
  final String iconCode;
  final double windSpeed;
  final int pressure;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.humidity,
    required this.description,
    required this.iconCode,
    required this.windSpeed,
    required this.pressure,
  });

  // Converte JSON para objeto Weather
  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'] ?? 'Cidade não encontrada',
      temperature: (json['main']['temp'] as num).toDouble(),
      humidity: json['main']['humidity'],
      description: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      pressure: json['main']['pressure'],
    );
  }

  // URL do ícone do clima
  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';
}