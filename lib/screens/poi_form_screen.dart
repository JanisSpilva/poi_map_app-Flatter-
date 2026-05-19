import 'package:flutter/material.dart';
import '../services/photo_service.dart';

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

  void _savePoi() {
    if (!_formKey.currentState!.validate()) return;

    // Later: save to SQLite
    Navigator.pop(context);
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