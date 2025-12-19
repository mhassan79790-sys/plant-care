import 'dart:io'; // Required for File
import 'dart:typed_data'; // Required for Uint8List
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart'; // Required for XFile

// The image data type we will pass around.
typedef PlatformFile = Object;

// --- Platform-Specific Helpers ---

class ImageFileWrapper {
  final Object file; // Can be dart:io/File or Uint8List (bytes)
  final String path; // Used for Firebase Storage upload reference

  ImageFileWrapper(this.file, this.path);

  bool get isWeb => kIsWeb;

  // Getter for mobile/desktop (File)
  File get mobileFile => file as File;

  // Getter for web (Uint8List)
  Uint8List get webBytes => file as Uint8List;
}

// Function to handle the image picking result
Future<ImageFileWrapper?> getPlatformFile(XFile? pickedFile) async {
  if (pickedFile == null) return null;

  if (kIsWeb) {
    // On the web, get the bytes directly
    final bytes = await pickedFile.readAsBytes();
    return ImageFileWrapper(bytes, pickedFile.name);
  } else {
    // On mobile/desktop, use dart:io.File
    return ImageFileWrapper(File(pickedFile.path), pickedFile.path);
  }
}
