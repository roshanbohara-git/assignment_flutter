// lib/screens/history_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Make sure intl is in pubspec.yaml
import '../services/firebase_service.dart';
import '../services/weather_service.dart';
import '../theme/app_colors.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final dt = timestamp.toDate();
    return DateFormat('MMM d, yyyy – h:mm a').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search History"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Clear All History',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear All History?'),
                  content: const Text(
                    'Are you sure you want to clear all search history?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await FirestoreService.clearAllHistory();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Search history cleared')),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.getSearchHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No search history found.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final city = docs[index]['name'] as String;
              final docId = docs[index].id;
              final timestamp = docs[index]['timestamp'] as Timestamp?;
              final formattedTime = formatTimestamp(timestamp);
              return _HistoryWeatherCard(
                city: city,
                docId: docId,
                formattedTimestamp: formattedTime,
              );
            },
          );
        },
      ),
    );
  }
}

class _HistoryWeatherCard extends StatelessWidget {
  final String city;
  final String docId;
  final String formattedTimestamp;

  const _HistoryWeatherCard({
    required this.city,
    required this.docId,
    required this.formattedTimestamp,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      // reuse WeatherService
      future: WeatherService.fetchWeather(city),
      builder: (context, snapshot) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: ListTile(
            leading: snapshot.connectionState == ConnectionState.waiting
                ? const CircularProgressIndicator(strokeWidth: 2)
                : snapshot.hasData
                ? Image.network(
                    'https://openweathermap.org/img/wn/${snapshot.data!['weather'][0]['icon']}@2x.png',
                    width: 40,
                    height: 40,
                  )
                : const Icon(Icons.cloud_off, color: AppColors.textSecondary),
            title: Text(city),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                snapshot.hasData
                    ? Text(snapshot.data!['weather'][0]['description'])
                    : const Text("Loading..."),
                Text(
                  formattedTimestamp,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            trailing: Row(
              // Wrap trailing with a Row to hold multiple widgets
              mainAxisSize:
                  MainAxisSize.min, // Essential to keep the row compact
              children: [
                if (snapshot
                    .hasData) // Only show temperature if data is available
                  Text(
                    '${snapshot.data!['main']['temp'].toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.primary, // Using your AppColors
                    ),
                  ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  onPressed: () => FirestoreService.removeHistoryEntry(docId),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
