// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/weather_service.dart';
import '../services/firebase_service.dart';
import 'history_screen.dart';
import '../auth/auth_service.dart';
import '../theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();
  Map<String, dynamic>? _weatherData;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _searchWeather() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final data = await WeatherService.fetchWeather(city);
    setState(() {
      _weatherData = data;
      _isLoading = false;
      if (data == null) {
        _errorMessage = "City not found. Please try again.";
      }
    });

    if (data != null) {
      await FirestoreService.addOrUpdateSearchHistory(city);
    }
  }

  Future<void> _handleAuth() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      await AuthService.signInWithGoogle();
    } else {
      await FirebaseAuth.instance.signOut();
    }
    setState(() {}); // Rebuild UI to reflect login/logout
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final isLoggedIn = currentUser != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Search History',
            onPressed: () {
              if (isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryScreen(),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please sign in to view history'),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: Icon(isLoggedIn ? Icons.logout : Icons.login),
            onPressed: _handleAuth,
            tooltip: isLoggedIn ? 'Sign Out' : 'Sign In with Google',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Welcome To Weather App',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _cityController,
            decoration: const InputDecoration(
              hintText: 'e.g., London, New York',
              labelText: 'Enter City Name',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (_) => _searchWeather(),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _searchWeather,
            child: const Text('Search'),
          ),
          const SizedBox(height: 24),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Center(
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
            )
          else if (_weatherData != null)
            _WeatherInfoCard(weatherData: _weatherData!)
          else
            const Center(
              child: Text(
                'Search for a city to see the weather',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeatherInfoCard extends StatelessWidget {
  final Map<String, dynamic> weatherData;

  const _WeatherInfoCard({required this.weatherData});

  @override
  Widget build(BuildContext context) {
    final cityName = weatherData['name'] ?? 'Unknown';
    final temp = weatherData['main']?['temp'] ?? 0.0;
    final description =
        weatherData['weather']?[0]?['description'] ?? 'No description';
    final iconCode = weatherData['weather']?[0]?['icon'] ?? '01d';

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Image.network(
              'https://openweathermap.org/img/wn/$iconCode@4x.png',
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.cloud_off,
                size: 80,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              cityName,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              '${temp.toStringAsFixed(1)}°C',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description[0].toUpperCase() + description.substring(1),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
