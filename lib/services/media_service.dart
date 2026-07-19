import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class MediaService {
  static final MediaService _instance = MediaService._internal();
  factory MediaService() => _instance;
  MediaService._internal();

  final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery or camera
  Future<String?> pickImage({required ImageSource source}) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return file?.path;
    } catch (e) {
      debugPrint("MediaService pickImage error: $e");
      return null;
    }
  }

  /// Pick a video from gallery or camera (e.g. for Video Note)
  Future<String?> pickVideo({required ImageSource source}) async {
    try {
      final XFile? file = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 15),
      );
      return file?.path;
    } catch (e) {
      debugPrint("MediaService pickVideo error: $e");
      return null;
    }
  }

  /// Save file to public downloads/pictures folder on device
  Future<String?> saveFileToDevice(String sourcePath, String category) async {
    try {
      final File sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) return null;

      // Ask for storage permission if needed (especially on older Android)
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (status.isDenied) {
          // Fallback, we try to write anyway or use standard path
        }
      }

      Directory? appDocDir;
      if (Platform.isAndroid) {
        // Try saving to Android Downloads folder
        appDocDir = Directory('/storage/emulated/0/Download');
        if (!await appDocDir.exists()) {
          appDocDir = await getExternalStorageDirectory();
        }
      } else {
        appDocDir = await getApplicationDocumentsDirectory();
      }

      if (appDocDir == null) return null;

      final String fileName = "${category}_${DateTime.now().millisecondsSinceEpoch}.${sourcePath.split('.').last}";
      final String targetPath = "${appDocDir.path}/$fileName";
      
      final File targetFile = await sourceFile.copy(targetPath);
      return targetFile.path;
    } catch (e) {
      debugPrint("MediaService saveFileToDevice error: $e");
      return null;
    }
  }
}
