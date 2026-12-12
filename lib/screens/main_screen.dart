import 'package:flutter/material.dart';
import '../providers/country_provider.dart';
import 'explore_screen.dart';
import 'my_trips_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final CountryProvider _provider = CountryProvider();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _provider.loadCountries();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ExploreScreen(provider: _provider),
      MyTripsScreen(provider: _provider),
    ];

    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return Scaffold(
          body: pages[_currentIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.public),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.luggage),
                label: 'My Trips',
              ),
            ],
          ),
        );
      },
    );
  }
}