import 'dart:io';

import 'package:flutter/material.dart';

class PoiDetailScreen extends StatelessWidget {
  final String title;
  final String address;
  final String history;
  final String information;
  final String tags;
  final List<String> photoPaths;

  const PoiDetailScreen({
    super.key,
    required this.title,
    required this.address,
    required this.history,
    required this.information,
    required this.tags,
    required this.photoPaths,
  });

  void _openPhoto(BuildContext context, String path) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenPhotoViewer(path: path),
      ),
    );
  }

  Widget _section(String heading, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(text),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Address', address),
          _section('History', history),
          _section('Information', information),
          _section('Tags', tags),

          const Text(
            'Photos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (photoPaths.isEmpty)
            const Text('No photos yet')
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: photoPaths.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final path = photoPaths[index];

                return GestureDetector(
                  onTap: () => _openPhoto(context, path),
                  child: Image.file(
                    File(path),
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class FullScreenPhotoViewer extends StatelessWidget {
  final String path;

  const FullScreenPhotoViewer({
    super.key,
    required this.path,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.file(File(path)),
        ),
      ),
    );
  }
}