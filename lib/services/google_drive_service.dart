import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this.headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(headers);
    return _client.send(request);
  }
}

class GoogleDriveService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveFileScope,
    ],
  );

  Future<drive.DriveApi?> _getDriveApi() async {
    final account = await _googleSignIn.signIn();

    if (account == null) return null;

    final headers = await account.authHeaders;
    final client = GoogleAuthClient(headers);

    return drive.DriveApi(client);
  }

  Future<String?> uploadPoiJson({
    required String poiId,
    required Map<String, dynamic> data,
  }) async {
    final driveApi = await _getDriveApi();

    if (driveApi == null) return null;

    final jsonText = jsonEncode(data);
    final bytes = utf8.encode(jsonText);

    final media = drive.Media(
      Stream.value(bytes),
      bytes.length,
      contentType: 'application/json',
    );

    final file = drive.File()
      ..name = '$poiId.json'
      ..mimeType = 'application/json';

    final uploaded = await driveApi.files.create(
      file,
      uploadMedia: media,
    );

    return uploaded.id;
  }

  Future<String?> uploadPhoto({
    required String filePath,
    required String photoId,
  }) async {
    final driveApi = await _getDriveApi();

    if (driveApi == null) return null;

    final fileToUpload = File(filePath);

    final media = drive.Media(
      fileToUpload.openRead(),
      await fileToUpload.length(),
    );

    final file = drive.File()
      ..name = '$photoId.jpg';

    final uploaded = await driveApi.files.create(
      file,
      uploadMedia: media,
    );

    return uploaded.id;
  }
}