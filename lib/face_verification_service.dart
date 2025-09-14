// import 'dart:async';
// import 'dart:io';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'package:flutter/services.dart';
// import 'package:tensorflow_face_verification/tensorflow_face_verification.dart';
//
// class FaceVerificationService {
//   /// Initialize the FaceNet model
//   static Future<void> init() async {
//     await FaceVerification.init(modelPath: 'assets/models/facenet.tflite');
//   }
//
//   /// Convert File → ui.Image
//   static Future<ui.Image> _fileToUiImage(File file) async {
//     final Uint8List bytes = await file.readAsBytes();
//     final Completer<ui.Image> completer = Completer();
//
//     ui.decodeImageFromList(bytes, (ui.Image img) {
//       completer.complete(img);
//     });
//
//     return completer.future;
//   }
//
//   /// Compare two faces
//   static Future<bool> compareFaces(File img1, File img2,
//       {double threshold = 0.6}) async {
//     final ui.Image image1 = await _fileToUiImage(img1);
//     final ui.Image image2 = await _fileToUiImage(img2);
//
//     final emb1 = await FaceVerification.instance.extractFaceEmbedding(image1);
//     final emb2 = await FaceVerification.instance.extractFaceEmbedding(image2);
//
//     // Calculate Euclidean distance
//     double distance = FaceVerification.instance.calculateDistance(emb1, emb2);
//
//     print("Similarity Score: $distance");
//
//     return distance < threshold; // lower = more similar
//   }
// }
