import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../providers/country_provider.dart';

class MyTripsScreen extends StatelessWidget {
  final CountryProvider provider;

  const MyTripsScreen({super.key, required this.provider});

  String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: provider,
      builder: (context, _) {
        final favs = provider.favoriteCountries;
        final trips = provider.trips;

        return Scaffold(
          appBar: AppBar(title: const Text('My Trips')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Favorites', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (favs.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text('No favorite countries yet.'),
                )
              else
                ...favs.map((country) {
                  final capital = country.capitals.isNotEmpty
                      ? country.capitals.first
                      : 'N/A';
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: country.flagUrl.isNotEmpty
                          ? Image.network(
                        country.flagUrl,
                        width: 52,
                        height: 34,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                        const Icon(Icons.flag),
                      )
                          : const Icon(Icons.flag),
                    ),
                    title: Text(country.name),
                    subtitle: Text(capital),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () => provider.toggleFavorite(country),
                    ),
                  );
                }),
              const Divider(height: 32),
              Text(
                'Planned trips',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (trips.isEmpty)
                const Text('No planned trips yet.')
              else
                ...trips.map((Trip trip) {
                  return Card(
                    elevation: 0,
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.45),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.flight),
                      title: Text(trip.destination),
                      subtitle: Text(
                        '${_formatDate(trip.startDate)} – ${_formatDate(trip.endDate)}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => provider.removeTrip(trip.id),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}