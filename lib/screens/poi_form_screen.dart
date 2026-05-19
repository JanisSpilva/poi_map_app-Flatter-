import 'package:flutter/material.dart';
import '../services/photo_service.dart';
import '../database/app_database.dart';
import '../services/sync_status.dart';


class PoiFormScreen extends StatefulWidget {
  const PoiFormScreen({super.key});

  @override
  State<PoiFormScreen> createState() => _PoiFormScreenState();
}

class _PoiFormScreenState extends State<PoiFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final addressController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final historyController = TextEditingController();
  final informationController = TextEditingController();
  final tagsController = TextEditingController();
  final PhotoService _photoService = PhotoService();
  final List<String> _photoPaths = [];

  Future<void> _savePoi() async {
    if (!_formKey.currentState!.validate()) return;

    final db = await AppDatabase.database;
    final now = DateTime.now().toIso8601String();
    final poiId = DateTime.now().millisecondsSinceEpoch.toString();

    await db.insert('pois', {
      'id': poiId,
      'title': titleController.text.trim(),
      'address': addressController.text.trim(),
      'latitude': double.parse(latitudeController.text.trim()),
      'longitude': double.parse(longitudeController.text.trim()),
      'history': historyController.text.trim(),
      'information': informationController.text.trim(),
      'tags': tagsController.text.trim(),
      'created_at': now,
      'updated_at': now,
      'sync_status': SyncStatus.localNew,
    });

    for (final path in _photoPaths) {
      final photoId = DateTime.now().microsecondsSinceEpoch.toString();

      await db.insert('poi_photos', {
        'id': photoId,
        'poi_id': poiId,
        'local_path': path,
        'drive_file_id': null,
        'created_at': now,
        'sync_status': SyncStatus.localNew,
      });
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    titleController.dispose();
    addressController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    historyController.dispose();
    informationController.dispose();
    tagsController.dispose();
    super.dispose();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add POI'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _field('Title', titleController),
              _field('Address', addressController),
              _field(
                'Latitude',
                latitudeController,
                keyboardType: TextInputType.number,
              ),
              _field(
                'Longitude',
                longitudeController,
                keyboardType: TextInputType.number,
              ),
              _field('History', historyController, maxLines: 4),
              _field('Information', informationController, maxLines: 4),
              _field('Tags', tagsController),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final path = await _photoService.pickAndSavePhoto();

                  if (path != null) {
                    setState(() {
                      _photoPaths.add(path);
                    });
                  }
                },
                icon: const Icon(Icons.photo),
                label: const Text('Add Photos'),
              ),
              Text('Selected photos: ${_photoPaths.length}'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _savePoi,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}