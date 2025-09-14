// import 'dart:async';
// import 'dart:io';
// import 'dart:math';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image/image.dart' as img;
// import 'package:path_provider/path_provider.dart';
// import 'package:tensorflow_face_verification/tensorflow_face_verification.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await FaceVerificationService.init();
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: const FaceComparePage(),
//     );
//   }
// }
//
// class FaceComparePage extends StatefulWidget {
//   const FaceComparePage({super.key});
//
//   @override
//   State<FaceComparePage> createState() => _FaceComparePageState();
// }
//
// class _FaceComparePageState extends State<FaceComparePage> {
//   String _result = "Click Compare to check similarity";
//
//   Future<File> _loadAssetAsFile(String assetPath, String filename) async {
//     final byteData = await rootBundle.load(assetPath);
//     final buffer = byteData.buffer;
//     final tempDir = await getTemporaryDirectory();
//     final file = File("${tempDir.path}/$filename");
//     await file.writeAsBytes(
//       buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
//       flush: true,
//     );
//     return file;
//   }
//
//   Future<void> _compareFaces() async {
//     // Load both test images from assets into real files
//     final file1 = await _loadAssetAsFile("assets/images/image1.jpg", "img1.jpg");
//     final file2 = await _loadAssetAsFile("assets/images/image3.jpg", "img2.jpg");
//
//     bool isSame = await FaceVerificationService.compareFaces(file1, file2, threshold: 1.2);
//
//     setState(() {
//       _result = isSame
//           ? "✅ Same Person Detected"
//           : "❌ Different Persons Detected";
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Face Verification Demo")),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 Image.asset("assets/images/image1.jpg", width: 120),
//                 Image.asset("assets/images/image1.jpg", width: 120),
//               ],
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton(
//               onPressed: _compareFaces,
//               child: const Text("Compare Faces"),
//             ),
//             const SizedBox(height: 20),
//             Text(_result, style: const TextStyle(fontSize: 18)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class FaceVerificationService {
//   static Future<void> init() async {
//     await FaceVerification.init(modelPath: 'assets/models/facenet.tflite');
//   }
//
//   /// Convert File → img.Image (from package:image)
//   static Future<img.Image> _fileToImage(File file) async {
//     final Uint8List bytes = await file.readAsBytes();
//     final img.Image? decoded = img.decodeImage(bytes);
//     if (decoded == null) throw Exception("Could not decode image: ${file.path}");
//     return decoded;
//   }
//
//   /// Euclidean distance
//   static double _euclideanDistance(List<double> emb1, List<double> emb2) {
//     double sum = 0.0;
//     for (int i = 0; i < emb1.length; i++) {
//       sum += pow(emb1[i] - emb2[i], 2);
//     }
//     return sqrt(sum);
//   }
//
//   /// Compare two faces
//   static Future<bool> compareFaces(
//       File img1,
//       File img2, {
//         double threshold = 1.2, // more relaxed threshold
//       }) async {
//     final img.Image image1 = await _fileToImage(img1);
//     final img.Image image2 = await _fileToImage(img2);
//
//     final emb1 = await FaceVerification.instance.extractFaceEmbedding(image1);
//     final emb2 = await FaceVerification.instance.extractFaceEmbedding(image2);
//
//     final distance = _euclideanDistance(emb1, emb2);
//
//     debugPrint("Similarity Score: $distance");
//
//     return distance < threshold;
//   }
// }


//-------------------------------------------------------------------------------
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart' show rootBundle;
// import 'package:image/image.dart' as img;
//
// void main() {
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Image Comparison',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: ImageComparisonScreen(),
//     );
//   }
// }
//
// class ImageComparisonScreen extends StatefulWidget {
//   @override
//   _ImageComparisonScreenState createState() => _ImageComparisonScreenState();
// }
//
// class _ImageComparisonScreenState extends State<ImageComparisonScreen> {
//   bool? isIdentical;
//   double? similarityPercentage;
//   bool isLoading = false;
//
//   Future<void> compareImages() async {
//     setState(() {
//       isLoading = true;
//       isIdentical = null;
//       similarityPercentage = null;
//     });
//
//     try {
//       // Compare images
//       bool identical = await compareImagesBinary(
//         'assets/images/image1.jpg',
//         'assets/images/image1.jpg',
//       );
//
//       // Calculate similarity percentage
//       double similarity = await calculateImageSimilarityPercentage(
//         'assets/images/image1.jpg',
//         'assets/images/image1.jpg',
//       );
//
//       setState(() {
//         isIdentical = identical;
//         similarityPercentage = similarity;
//         isLoading = false;
//       });
//
//       print("Images identical? $identical");
//       print("Similarity percentage: ${(similarity * 100).toStringAsFixed(2)}%");
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//       });
//       print("Error comparing images: $e");
//     }
//   }
//
//   Future<bool> compareImagesBinary(String path1, String path2) async {
//     // Load both images as byte data
//     final data1 = await rootBundle.load(path1);
//     final data2 = await rootBundle.load(path2);
//
//     // Convert to Uint8List
//     Uint8List bytes1 = data1.buffer.asUint8List();
//     Uint8List bytes2 = data2.buffer.asUint8List();
//
//     // If length differs, images are different
//     if (bytes1.lengthInBytes != bytes2.lengthInBytes) {
//       return false;
//     }
//
//     // Decode images
//     final img1 = img.decodeImage(bytes1);
//     final img2 = img.decodeImage(bytes2);
//
//     if (img1 == null || img2 == null) return false;
//
//     // Compare dimensions
//     if (img1.width != img2.width || img1.height != img2.height) {
//       return false;
//     }
//
//     // Compare pixels
//     for (int y = 0; y < img1.height; y++) {
//       for (int x = 0; x < img1.width; x++) {
//         if (img1.getPixel(x, y) != img2.getPixel(x, y)) {
//           return false;
//         }
//       }
//     }
//
//     return true; // Images are identical
//   }
//
//   Future<double> calculateImageSimilarityPercentage(
//     String path1,
//     String path2,
//   ) async {
//     // Load both images as byte data
//     final data1 = await rootBundle.load(path1);
//     final data2 = await rootBundle.load(path2);
//
//     // Convert to Uint8List
//     Uint8List bytes1 = data1.buffer.asUint8List();
//     Uint8List bytes2 = data2.buffer.asUint8List();
//
//     // Decode images
//     final img1 = img.decodeImage(bytes1);
//     final img2 = img.decodeImage(bytes2);
//
//     if (img1 == null || img2 == null) return 0.0;
//
//     // Compare dimensions
//     if (img1.width != img2.width || img1.height != img2.height) {
//       return 0.0; // Can't compare different sizes
//     }
//
//     int diffCount = 0;
//     int totalPixels = img1.width * img1.height;
//
//     for (int y = 0; y < img1.height; y++) {
//       for (int x = 0; x < img1.width; x++) {
//         if (img1.getPixel(x, y) != img2.getPixel(x, y)) {
//           diffCount++;
//         }
//       }
//     }
//
//     return 1.0 -
//         (diffCount / totalPixels); // 1.0 = identical, 0.0 = totally different
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Image Comparison')),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               ElevatedButton(
//                 onPressed: isLoading ? null : compareImages,
//                 child: isLoading
//                     ? CircularProgressIndicator(color: Colors.white)
//                     : Text('Compare Images'),
//               ),
//               SizedBox(height: 20),
//               if (isIdentical != null) ...[
//                 Text(
//                   'Images are ${isIdentical! ? "IDENTICAL" : "DIFFERENT"}',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: isIdentical! ? Colors.green : Colors.red,
//                   ),
//                 ),
//               ],
//               if (similarityPercentage != null) ...[
//                 SizedBox(height: 10),
//                 Text(
//                   'Similarity: ${(similarityPercentage! * 100).toStringAsFixed(2)}%',
//                   style: TextStyle(fontSize: 16),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }