import 'package:flutter/material.dart';
import '../models/country.dart';
import '../models/trip.dart';
import '../providers/country_provider.dart';
import '../services/weather-service.dart';

class CountryDetailScreen extends StatefulWidget {
  final Country country;
  final CountryProvider provider;

  const CountryDetailScreen({
    super.key,
    required this.country,
    required this.provider,
  });

  @override
  State<CountryDetailScreen> createState() => _CountryDetailScreenState();
}

class _CountryDetailScreenState extends State<CountryDetailScreen> {
  final WeatherService _weatherService = WeatherService();
  Future<WeatherInfo>? _weatherFuture;

  @override
  void initState() {
    super.initState();
    if (widget.country.coordinates.length >= 2) {
      _weatherFuture = _weatherService.fetchCurrentWeather(
        lat: widget.country.coordinates[0],
        lng: widget.country.coordinates[1],
      );
    }
  }

  String _formatShortDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  Future<void> _openPlanTripDialog(BuildContext context) async {
    DateTimeRange? selectedRange;
    final notesController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Plan a trip to ${widget.country.name}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: now,
                        lastDate: DateTime(now.year + 5),
                        initialDateRange: selectedRange,
                      );
                      if (picked != null) {
                        setDialogState(() => selectedRange = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      selectedRange == null
                          ? 'Choose dates'
                          : '${_formatShortDate(selectedRange!.start)} – ${_formatShortDate(selectedRange!.end)}',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Notes',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: selectedRange == null
                      ? null
                      : () async {
                    final trip = Trip(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      destination: widget.country.name,
                      startDate: selectedRange!.start,
                      endDate: selectedRange!.end,
                      notes: notesController.text.trim(),
                    );
                    await widget.provider.addTrip(trip);
                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    notesController.dispose();
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.country;
    final capitalText = c.capitals.isNotEmpty ? c.capitals.first : 'N/A';
    final areaText = c.areaKm2 != null ? '${c.areaKm2} km²' : 'N/A';
    final currencyText =
    c.currencies.isNotEmpty ? c.currencies.join(', ') : 'N/A';

    return AnimatedBuilder(
      animation: widget.provider,
      builder: (context, _) {
        final isFav = widget.provider.isFavorite(c);

        return Scaffold(
          appBar: AppBar(
            title: Text(c.name),
            actions: [
              IconButton(
                onPressed: () => widget.provider.toggleFavorite(c),
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : null,
                ),
                tooltip: 'Favori',
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (c.flagUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    c.flagUrl,
                    height: 185,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 185,
                      child: Center(child: Icon(Icons.flag, size: 64)),
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              _infoRow('Capital', capitalText),
              _infoRow('Region', c.region),
              _infoRow('Population', '${c.population}'),
              _infoRow('Area', areaText),
              _infoRow('Currency', currencyText),
              const SizedBox(height: 16),
              if (_weatherFuture == null)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Coordinates unavailable for weather'),
                  ),
                )
              else
                FutureBuilder<WeatherInfo>(
                  future: _weatherFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Weather unavailable'),
                        ),
                      );
                    }
                    final w = snapshot.data!;
                    return Card(
                      elevation: 0,
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_queue, size: 42),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${w.temperature} °C',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(w.description),
                                Text('Wind: ${w.windSpeed.round()} km/h'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0E6B62),
                  ),
                  onPressed: () => _openPlanTripDialog(context),
                  icon: const Icon(Icons.flight_takeoff),
                  label: const Text('Plan a trip'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}