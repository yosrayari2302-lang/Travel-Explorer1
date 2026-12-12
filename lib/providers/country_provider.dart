import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/country.dart';
import '../models/trip.dart';
import '../services/country_service.dart';

class CountryProvider extends ChangeNotifier {
  final CountryService _countryService = CountryService();

  static const String _favsKey = 'favorite_countries';
  static const String _tripsKey = 'planned_trips';

  List<Country> _countries = [];
  bool _isLoading = false;
  String? _error;

  String _searchQuery = '';
  String _selectedRegion = 'All';

  final Set<String> _favoriteNames = <String>{};
  final List<Trip> _trips = <Trip>[];

  static const List<String> regions = [
    'All',
    'Africa',
    'Americas',
    'Asia',
    'Europe',
    'Oceania',
  ];

  List<Country> get countries => _countries;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedRegion => _selectedRegion;

  Set<String> get favoriteNames => Set.unmodifiable(_favoriteNames);

  List<Country> get favoriteCountries =>
      _countries.where((c) => _favoriteNames.contains(c.name)).toList();

  List<Trip> get trips => List.unmodifiable(_trips);

  List<Country> get filteredCountries {
    return _countries.where((country) {
      final matchesRegion = _selectedRegion == 'All' ||
          country.region.toLowerCase() == _selectedRegion.toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          country.name.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesRegion && matchesSearch;
    }).toList();
  }

  Future<void> loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedFavs = prefs.getStringList(_favsKey) ?? [];
    _favoriteNames
      ..clear()
      ..addAll(savedFavs);

    final rawTrips = prefs.getString(_tripsKey);
    _trips.clear();
    if (rawTrips != null && rawTrips.isNotEmpty) {
      final decoded = jsonDecode(rawTrips) as List<dynamic>;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          _trips.add(Trip.fromJson(item));
        }
      }
    }

    notifyListeners();
  }

  Future<void> loadCountries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await loadSavedData();
      _countries = await _countryService.fetchAllCountries();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setRegion(String region) {
    if (_selectedRegion == region) return;
    _selectedRegion = region;
    notifyListeners();
  }

  bool isFavorite(Country country) => _favoriteNames.contains(country.name);

  Future<void> toggleFavorite(Country country) async {
    if (_favoriteNames.contains(country.name)) {
      _favoriteNames.remove(country.name);
    } else {
      _favoriteNames.add(country.name);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favsKey, _favoriteNames.toList());
  }

  Future<void> _saveTrips() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tripsKey,
      jsonEncode(_trips.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> addTrip(Trip trip) async {
    _trips.add(trip);
    notifyListeners();
    await _saveTrips();
  }

  Future<void> removeTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _saveTrips();
  }
}