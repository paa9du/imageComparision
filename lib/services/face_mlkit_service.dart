import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class FaceMLKitService {
  static Future<File> copyAssetToFile(String assetPath, String filename) async {
    final byteData = await rootBundle.load(assetPath);
    final tempDir = await getTemporaryDirectory();
    final file = File("${tempDir.path}/$filename");
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file;
  }

  /// Convert File → img.Image
  static Future<img.Image> _fileToImage(File file) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception("Cannot decode image");
    return decoded;
  }

  /// Detect faces
  static Future<List<Face>> detectFaces(File file) async {
    final options = FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      enableLandmarks: true,
    );
    final faceDetector = FaceDetector(options: options);

    final inputImage = InputImage.fromFile(file);
    final faces = await faceDetector.processImage(inputImage);

    faceDetector.close();
    return faces;
  }

  /// Euclidean distance
  static double euclideanDistance(List<double> emb1, List<double> emb2) {
    double sum = 0;
    for (int i = 0; i < emb1.length; i++) {
      sum += pow(emb1[i] - emb2[i], 2);
    }
    return sqrt(sum);
  }

  /// Compare two images (currently using bounding box similarity)
  static Future<bool> compareFaces(
    File file1,
    File file2, {
    double threshold = 50,
  }) async {
    final faces1 = await detectFaces(file1);
    final faces2 = await detectFaces(file2);

    if (faces1.isEmpty || faces2.isEmpty) return false;

    // Simple comparison: distance between centers of largest face
    final f1 = faces1[0].boundingBox;
    final f2 = faces2[0].boundingBox;

    final dx = f1.center.dx - f2.center.dx;
    final dy = f1.center.dy - f2.center.dy;
    final distance = sqrt(dx * dx + dy * dy);

    return distance < threshold;
  }
}
