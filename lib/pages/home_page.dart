import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../models/weather.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Controllers e variáveis de estado
  final TextEditingController _cityController = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  
  Weather? _weather;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Lista de cidades sugeridas para exemplo
  final List<String> _suggestedCities = [
    'São Paulo',
    'Rio de Janeiro',
    'Belo Horizonte',
    'Porto Alegre',
    'Salvador',
    'Curitiba',
    'Brasília',
    'Fortaleza',
    'Recife',
    'Manaus',
    'Florianópolis',
    'Vitória',
  ];

  // Função para buscar o clima
  Future<void> _fetchWeather() async {
    final cityName = _cityController.text.trim();
    
    if (cityName.isEmpty) {
      setState(() {
        _errorMessage = 'Por favor, digite o nome de uma cidade.';
        _weather = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _weather = null;
    });

    try {
      final weather = await _weatherService.fetchWeather(cityName);
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Previsão do Tempo',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade400,
              Colors.blue.shade100,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Card de busca
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Campo de texto
                        TextField(
                          controller: _cityController,
                          decoration: InputDecoration(
                            labelText: 'Digite o nome da cidade',
                            hintText: 'Ex: São Paulo, Rio de Janeiro, Brasília...',
                            prefixIcon: const Icon(Icons.location_city),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          onSubmitted: (_) => _fetchWeather(),
                        ),
                        const SizedBox(height: 20),
                        
                        // Botão de busca
                        ElevatedButton(
                          onPressed: _fetchWeather,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: const Text(
                            'Buscar Clima',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Cidades sugeridas
                        const Text(
                          'Cidades sugeridas:',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _suggestedCities.map((city) {
                            return ActionChip(
                              label: Text(city),
                              onPressed: () {
                                _cityController.text = city;
                                _fetchWeather();
                              },
                              backgroundColor: Colors.blue.shade100,
                              elevation: 2,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Indicador de carregamento
                if (_isLoading)
                  const Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(
                          color: Colors.white,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Buscando informações do clima...',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Mensagem de erro
                if (_errorMessage != null)
                  Card(
                    color: Colors.red.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red.shade700,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                
                // Card com dados do clima
                if (_weather != null)
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Nome da cidade
                          Text(
                            _weather!.cityName,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Ícone do clima
                          Image.network(
                            _weather!.iconUrl,
                            width: 100,
                            height: 100,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.cloud,
                                size: 80,
                                color: Colors.blue,
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          
                          // Descrição do clima
                          Text(
                            _weather!.description.toUpperCase(),
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Temperatura principal
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _weather!.temperature.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 64,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                '°C',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Informações adicionais
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Umidade
                              _buildInfoCard(
                                icon: Icons.water_drop,
                                label: 'Umidade',
                                value: '${_weather!.humidity}%',
                                color: Colors.blue.shade700,
                              ),
                              
                              Container(
                                height: 50,
                                width: 1,
                                color: Colors.grey.shade300,
                              ),
                              
                              // Velocidade do vento
                              _buildInfoCard(
                                icon: Icons.air,
                                label: 'Vento',
                                value: '${_weather!.windSpeed.toStringAsFixed(1)} km/h',
                                color: Colors.green.shade700,
                              ),
                              
                              Container(
                                height: 50,
                                width: 1,
                                color: Colors.grey.shade300,
                              ),
                              
                              // Pressão atmosférica
                              _buildInfoCard(
                                icon: Icons.speed,
                                label: 'Pressão',
                                value: '${_weather!.pressure} hPa',
                                color: Colors.orange.shade700,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                // Rodapé com instruções
                const SizedBox(height: 30),
                if (_errorMessage == null && !_isLoading && _weather == null)
                  Card(
                    color: Colors.white.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 40,
                            color: Colors.blue.shade700,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Digite o nome de uma cidade e clique em buscar\npara ver as informações do clima!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}