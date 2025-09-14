// import 'dart:typed_data';
// import 'package:flutter/services.dart' show rootBundle;
// import 'package:image/image.dart' as img;
//
// Future<bool> compareImages(String path1, String path2) async {
//   // Load both images as byte data
//   final data1 = await rootBundle.load(path1);
//   final data2 = await rootBundle.load(path2);
//
//   // Convert to Uint8List
//   Uint8List bytes1 = data1.buffer.asUint8List();
//   Uint8List bytes2 = data2.buffer.asUint8List();
//
//   // If length differs, images are different
//   if (bytes1.lengthInBytes != bytes2.lengthInBytes) {
//     return false;
//   }
//
//   // Decode images
//   final img1 = img.decodeImage(bytes1);
//   final img2 = img.decodeImage(bytes2);
//
//   if (img1 == null || img2 == null) return false;
//
//   // Compare dimensions
//   if (img1.width != img2.width || img1.height != img2.height) {
//     return false;
//   }
//
//   // Compare pixels
//   for (int y = 0; y < img1.height; y++) {
//     for (int x = 0; x < img1.width; x++) {
//       if (img1.getPixel(x, y) != img2.getPixel(x, y)) {
//         return false;
//       }
//     }
//   }
//
//   return true; // Images are identical
// }
//
// double calculateImageSimilarity(img.Image img1, img.Image img2) {
//   if (img1.width != img2.width || img1.height != img2.height) {
//     return 0.0; // Can't compare different sizes
//   }
//
//   int diffCount = 0;
//   int totalPixels = img1.width * img1.height;
//
//   for (int y = 0; y < img1.height; y++) {
//     for (int x = 0; x < img1.width; x++) {
//       if (img1.getPixel(x, y) != img2.getPixel(x, y)) {
//         diffCount++;
//       }
//     }
//   }
//
//   return 1.0 -
//       (diffCount / totalPixels); // 1.0 = identical, 0.0 = totally different
// }
