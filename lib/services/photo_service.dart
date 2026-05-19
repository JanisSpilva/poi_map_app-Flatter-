import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndSavePhoto() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile == null) return null;

    final appDir = await getApplicationDocumentsDirectory();

    final photosDir = Directory('${appDir.path}/poi_photos');

    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${basename(pickedFile.path)}';

    final savedImage = await File(pickedFile.path).copy(
      '${photosDir.path}/$fileName',
    );

    return savedImage.path;
  }
}