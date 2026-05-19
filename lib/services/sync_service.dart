import '../database/app_database.dart';
import 'google_drive_service.dart';

class SyncService {
  final GoogleDriveService _driveService = GoogleDriveService();

  Future<void> syncUnsyncedPois() async {
    final db = await AppDatabase.database;

    final unsyncedPois = await db.query(
      'pois',
      where: 'sync_status = ?',
      whereArgs: ['unsynced'],
    );

    for (final poi in unsyncedPois) {
      final poiId = poi['id'].toString();

      final driveFileId = await _driveService.uploadPoiJson(
        poiId: poiId,
        data: poi,
      );

      if (driveFileId != null) {
        await db.update(
          'pois',
          {
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [poiId],
        );
      }
    }
  }

  Future<void> syncUnsyncedPhotos() async {
    final db = await AppDatabase.database;

    final unsyncedPhotos = await db.query(
      'poi_photos',
      where: 'sync_status = ?',
      whereArgs: ['unsynced'],
    );

    for (final photo in unsyncedPhotos) {
      final photoId = photo['id'].toString();
      final localPath = photo['local_path'].toString();

      final driveFileId = await _driveService.uploadPhoto(
        filePath: localPath,
        photoId: photoId,
      );

      if (driveFileId != null) {
        await db.update(
          'poi_photos',
          {
            'drive_file_id': driveFileId,
            'sync_status': 'synced',
          },
          where: 'id = ?',
          whereArgs: [photoId],
        );
      }
    }
  }

  Future<void> syncAll() async {
    await syncUnsyncedPois();
    await syncUnsyncedPhotos();
  }
}