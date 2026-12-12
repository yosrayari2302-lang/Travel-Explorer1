import 'package:flutter/material.dart';
import '../providers/country_provider.dart';
import 'country_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  final CountryProvider provider;

  const ExploreScreen({super.key, required this.provider});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Explorer')),
      body: AnimatedBuilder(
        animation: widget.provider,
        builder: (context, _) {
          if (widget.provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (widget.provider.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.provider.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: widget.provider.loadCountries,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final countries = widget.provider.filteredCountries;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: widget.provider.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un pays...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: CountryProvider.regions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final region = CountryProvider.regions[index];
                    return ChoiceChip(
                      label: Text(region == 'All' ? 'Tous' : region),
                      selected: widget.provider.selectedRegion == region,
                      onSelected: (_) => widget.provider.setRegion(region),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: countries.isEmpty
                    ? const Center(child: Text('Aucun pays trouvé'))
                    : ListView.builder(
                  itemCount: countries.length,
                  itemBuilder: (context, index) {
                    final country = countries[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: country.flagUrl.isNotEmpty
                            ? Image.network(
                          country.flagUrl,
                          width: 56,
                          height: 36,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox(
                            width: 56,
                            height: 36,
                            child: Icon(Icons.flag),
                          ),
                        )
                            : const SizedBox(
                          width: 56,
                          height: 36,
                          child: Icon(Icons.flag),
                        ),
                      ),
                      title: Text(country.name),
                      subtitle: Text(country.region),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CountryDetailScreen(
                              country: country,
                              provider: widget.provider,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}