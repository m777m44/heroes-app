import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/weather_model.dart';
import '../providers/app_provider.dart';
import '../services/weather_service.dart';
import '../widgets/glass_card.dart';

class CitySearchScreen extends StatefulWidget {
  const CitySearchScreen({super.key});

  @override
  State<CitySearchScreen> createState() => _CitySearchScreenState();
}

class _CitySearchScreenState extends State<CitySearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<CityResult> _results = [];
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _searching = false;
      });
      return;
    }

    setState(() => _searching = true);
    final provider = context.read<AppProvider>();
    final service = WeatherService(
      client: provider.httpClient,
      apiKey: provider.apiKey,
    );
    try {
      final results = await service.searchCities(query);
      if (mounted) {
        setState(() {
          _results = results;
          _searching = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('اختر مدينة'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: GlassCard(
                child: TextField(
                  controller: _controller,
                  onChanged: (value) => _search(value),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن أي مدينة (بغداد، الموصل، لندن، نيويورك...)',
                    hintStyle: GoogleFonts.cairo(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: _searching
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            Expanded(
              child: _results.isEmpty && !_searching
                  ? const Center(
                      child: Text(
                        'اكتب اسم مدينة للبحث',
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final city = _results[index];
                        return ListTile(
                          leading: const Icon(Icons.location_city, color: Colors.white70),
                          title: Text(
                            city.label,
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'خط عرض: ${city.lat.toStringAsFixed(4)}, خط طول: ${city.lon.toStringAsFixed(4)}',
                            style: const TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                          onTap: () {
                            context.read<AppProvider>().selectCity(
                                  name: city.name,
                                  country: city.country,
                                  lat: city.lat,
                                  lon: city.lon,
                                );
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class CityResult {
  final String name;
  final String country;
  final double lat;
  final double lon;
  final String label;

  CityResult({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
    required this.label,
  });
}