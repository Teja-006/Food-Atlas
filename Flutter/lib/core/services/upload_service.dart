import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../api/api_client.dart';
import '../config/app_config.dart';

/// Sends photos to the Food Atlas backend, which stores them on Cloudinary and returns links.
/// The app never talks to Cloudinary directly, so no storage secrets are needed here.
class UploadService {
  Future<List<String>> uploadImages(List<XFile> files) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const ApiException('Please sign in to upload photos.', statusCode: 401);
    }
    final token = await user.getIdToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.apiBaseUrl}/api/uploads/images'),
    )..headers['Authorization'] = 'Bearer $token';

    for (final file in files) {
      request.files.add(http.MultipartFile.fromBytes(
        'files',
        await file.readAsBytes(),
        filename: file.name.isEmpty ? 'photo.jpg' : file.name,
      ));
    }

    try {
      final streamed = await request.send().timeout(const Duration(seconds: 120));
      final text = await streamed.stream.bytesToString();
      final body = text.isEmpty ? null : jsonDecode(text);

      if (streamed.statusCode >= 400) {
        throw ApiException(
          _messageOf(body, streamed.statusCode),
          statusCode: streamed.statusCode,
        );
      }
      final urls = (body as Map<String, dynamic>)['urls'] as List? ?? const [];
      return urls.whereType<String>().toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Photos could not be uploaded. Check your connection.');
    }
  }

  String _messageOf(dynamic body, int status) {
    if (status == 401) return 'Please sign in to upload photos.';
    if (body is Map && body['detail'] is String) return body['detail'] as String;
    return 'Photos could not be uploaded (error $status).';
  }
}
