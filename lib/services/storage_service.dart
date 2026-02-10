import 'dart:io';
import 'package:intl/intl.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class StorageService {
  Future<String?> saveAnalyzedPhoto(String originalPath, String objectName) async {
    try {
      // 1. Generate new filename
      final DateTime now = DateTime.now();
      
      // Format: ObjectName_HH-mm_dd-MM-yyyy
      // Avoid characters that might be invalid in filenames like ':' or '/'
      final String timeStr = DateFormat('HH-mm').format(now);
      final String dateStr = DateFormat('dd-MM-yyyy').format(now);
      
      // Sanitize object name to remove spaces or weird chars
      final String sanitizedObject = objectName.replaceAll(' ', '_');
      
      final String newFileName = "${sanitizedObject}_${timeStr}_$dateStr.jpg";

      // 2. Prepare destination path (Temporary location with new name)
      // Usually we need to save to gallery directly for user visibility
      // Renaming the File simply implies renaming it before saving to gallery?
      // GallerySaver saves the *content* of the file. It might not preserve the filename visible in common Gallery apps depending on OS implementation.
      // However, on Android/iOS standard galleries often use metadata or internal naming.
      // We will try to rename the file locally first, then save it.
      
      final Directory tempDir = await getTemporaryDirectory();
      final String newPath = path.join(tempDir.path, newFileName);
      
      final File originalFile = File(originalPath);
      final File newFile = await originalFile.copy(newPath);

      // 3. Save to Gallery
      // GallerySaver doesn't support specifying the customized filename easily on all platforms, 
      // but passing the file with the correct name helps.
      final bool? result = await GallerySaver.saveImage(newFile.path, albumName: "NamePhoto");
      
      if (result == true) {
        // Cleanup temp files
        // originalFile.delete(); // Optional: kept by Camera plugin usually in cache
        // newFile.delete(); // We can keep or delete
        return newFileName;
      } else {
        return null;
      }
    } catch (e) {
      print("Storage Error: $e");
      return null;
    }
  }
}
