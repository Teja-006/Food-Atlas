import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../api/api_client.dart';
import '../config/app_config.dart';

/// Uploads photos to Cloudinary with the unsigned upload preset.
class UploadService {
  Future<String> uploadImage(XFile file) async {
    if (AppConfig.cloudinaryCloudName.isEmpty || AppConfig.cloudinaryUploadPreset.isEmpty) {
      throw const ApiException(
        'Photo upload is not configured. Add the Cloudinary values when you run the app.',
      );
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        await file.readAsBytes(),
        filename: file.name,
      ));

    try {
      final streamed = await request.send().timeout(const Duration(seconds: 60));
      final body = jsonDecode(await streamed.stream.bytesToString()) as Map<String, dynamic>;
      if (streamed.statusCode >= 400 || body['secure_url'] == null) {
        throw const ApiException('A photo could not be uploaded. Try again.');
      }
      return body['secure_url'] as String;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('A photo could not be uploaded. Check your connection.');
    }
  }
}
