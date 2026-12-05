
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../api/api_client.dart';
import '../config/app_config.dart';

class ProfileImageUpload {
  const ProfileImageUpload({
    required this.url,
    required this.publicId,
  });

  final String url;
  final String publicId;
}

/// Uploads photos through the Food Atlas backend.
class UploadService {
  /// Existing restaurant/single-image upload method.
  Future<String> uploadImage(XFile file) async {
    final urls = await uploadImages([file]);

    if (urls.isEmpty) {
      throw const ApiException(
        'Photo upload failed. Please try again.',
      );
    }

    return urls.first;
  }

  /// Existing restaurant/multiple-image upload method.
  Future<List<String>> uploadImages(List<XFile> files) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw const ApiException(
        'Please sign in to upload photos.',
        statusCode: 401,
      );
    }

    final token = await user.getIdToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.apiBaseUrl}/api/uploads/images'),
    )..headers['Authorization'] = 'Bearer $token';

    for (final file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'files',
          await file.readAsBytes(),
          filename: file.name.isEmpty ? 'photo.jpg' : file.name,
        ),
      );
    }

    try {
      final streamed =
          await request.send().timeout(const Duration(seconds: 120));
      final responseText = await streamed.stream.bytesToString();
      final body = responseText.isEmpty ? null : jsonDecode(responseText);

      if (streamed.statusCode >= 400) {
        throw ApiException(
          _messageOf(body, streamed.statusCode),
          statusCode: streamed.statusCode,
        );
      }

      final urls =
          (body as Map<String, dynamic>)['urls'] as List? ?? const [];

      return urls.whereType<String>().toList();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Photos could not be uploaded. Check your connection.',
      );
    }
  }

  /// Uploads a profile picture and returns its URL and Cloudinary public ID.
  Future<ProfileImageUpload> uploadProfileImage(XFile file) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw const ApiException(
        'Please sign in to upload photos.',
        statusCode: 401,
      );
    }

    final token = await user.getIdToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.apiBaseUrl}/api/uploads/profile-image'),
    )
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          await file.readAsBytes(),
          filename: file.name.isEmpty ? 'profile.jpg' : file.name,
        ),
      );

    try {
      final streamed =
          await request.send().timeout(const Duration(seconds: 120));
      final responseText = await streamed.stream.bytesToString();
      final body = responseText.isEmpty ? null : jsonDecode(responseText);

      if (streamed.statusCode >= 400) {
        throw ApiException(
          _messageOf(body, streamed.statusCode),
          statusCode: streamed.statusCode,
        );
      }

      if (body is! Map<String, dynamic> ||
          body['url'] is! String ||
          body['public_id'] is! String) {
        throw const ApiException(
          'Photo storage returned an invalid response.',
        );
      }

      return ProfileImageUpload(
        url: body['url'] as String,
        publicId: body['public_id'] as String,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Profile photo could not be uploaded. Check your connection.',
      );
    }
  }

  String _messageOf(dynamic body, int status) {
    if (status == 401) {
      return 'Please sign in to upload photos.';
    }

    if (body is Map && body['detail'] is String) {
      return body['detail'] as String;
    }

    return 'Photos could not be uploaded (error $status).';
  }
}
