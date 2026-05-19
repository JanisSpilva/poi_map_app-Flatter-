import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'poi_form_screen.dart';
import 'poi_detail_screen.dart';
import '../database/app_database.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Set<Marker> _markers = {};
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(56.9496, 24.1052), // Riga
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    _loadPois();
  }

  Future<void> _searchPois(String value) async {
      if (value.trim().isEmpty) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
        return;
      }

      final results = await AppDatabase.searchPois(value.trim());

      setState(() {
        _searchResults = results;
        _isSearching = true;
      });
    }

  Future<void> _loadPois() async {
    final db = await AppDatabase.database;

    final pois = await db.query(
      'pois',
      where: 'sync_status != ?',
      whereArgs: ['deleted_pending'],
    );

    final markers = pois.map((poi) {
      return Marker(
        markerId: MarkerId(poi['id'].toString()),
        position: LatLng(
          (poi['latitude'] as num).toDouble(),
          (poi['longitude'] as num).toDouble(),
        ),
        infoWindow: InfoWindow(
          title: poi['title']?.toString() ?? '',
          snippet: poi['address']?.toString() ?? '',
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PoiDetailScreen(
                title: poi['title']?.toString() ?? '',
                address: poi['address']?.toString() ?? '',
                history: poi['history']?.toString() ?? '',
                information: poi['information']?.toString() ?? '',
                tags: poi['tags']?.toString() ?? '',
                photoPaths: const [],
              ),
            ),
          );
        },
      );
    }).toSet();

    setState(() {
      _markers.clear();
      _markers.addAll(markers);
    });
  }

  Future<void> _addNewPoi() async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PoiFormScreen(),
      ),
    );

    if (saved == true) {
      _loadPois();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialPosition,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),

          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Card(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search POIs...',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
                onChanged: _searchPois,
              ),
            ),
          ),

          if (_isSearching)
            Positioned(
              top: 100,
              left: 16,
              right: 16,
              child: Card(
                child: SizedBox(
                  height: 220,
                  child: ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final poi = _searchResults[index];

                      return ListTile(
                        title: Text(poi['title'] ?? ''),
                        subtitle: Text(poi['address'] ?? ''),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewPoi,
        child: const Icon(Icons.add),
      ),
    );
  }
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}