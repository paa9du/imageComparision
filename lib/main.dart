// import 'dart:typed_data';
// import 'dart:math';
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
//       title: 'Advanced Image Comparison',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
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
//   String comparisonResult = '';
//   String image1Path = 'assets/images/image1.jpg';
//   String image2Path = 'assets/images/image3.jpg';
//
//   Future<void> compareImages() async {
//     setState(() {
//       isLoading = true;
//       isIdentical = null;
//       similarityPercentage = null;
//       comparisonResult = '';
//     });
//
//     try {
//       // Load and decode images
//       final img1 = await loadImage(image1Path);
//       final img2 = await loadImage(image2Path);
//
//       if (img1 == null || img2 == null) {
//         setState(() {
//           isLoading = false;
//           comparisonResult = 'Error: Could not load images';
//         });
//         return;
//       }
//
//       // Binary comparison (exact match)
//       bool identical = await compareImagesBinary(img1, img2);
//
//       // Calculate similarity percentage using SSIM
//       double similarity = await calculateSSIM(img1, img2);
//
//       setState(() {
//         isIdentical = identical;
//         similarityPercentage = similarity;
//         isLoading = false;
//
//         if (identical) {
//           comparisonResult = 'Images are identical';
//         } else if (similarity > 0.8) {
//           comparisonResult = 'Images show the same person/object';
//         } else if (similarity > 0.5) {
//           comparisonResult = 'Images are somewhat similar';
//         } else {
//           comparisonResult = 'Images are different';
//         }
//       });
//
//       print("Images identical? $identical");
//       print("SSIM Similarity: ${(similarity * 100).toStringAsFixed(2)}%");
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//         comparisonResult = 'Error: ${e.toString()}';
//       });
//       print("Error comparing images: $e");
//     }
//   }
//
//   Future<img.Image?> loadImage(String path) async {
//     try {
//       final data = await rootBundle.load(path);
//       final bytes = data.buffer.asUint8List();
//       return img.decodeImage(bytes);
//     } catch (e) {
//       print("Error loading image: $e");
//       return null;
//     }
//   }
//
//   Future<bool> compareImagesBinary(img.Image img1, img.Image img2) async {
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
//   // Calculate Structural Similarity Index (SSIM)
//   Future<double> calculateSSIM(img.Image img1, img.Image img2) async {
//     // Resize images to same dimensions if needed
//     final width = min(img1.width, img2.width);
//     final height = min(img1.height, img2.height);
//
//     if (img1.width != width || img1.height != height) {
//       img1 = img.copyResize(img1, width: width, height: height);
//     }
//
//     if (img2.width != width || img2.height != height) {
//       img2 = img.copyResize(img2, width: width, height: height);
//     }
//
//     // Convert to grayscale for simpler comparison
//     final gray1 = img.grayscale(img1);
//     final gray2 = img.grayscale(img2);
//
//     // Constants for SSIM calculation
//     const double k1 = 0.01;
//     const double k2 = 0.03;
//     const double L = 255; // Maximum pixel value
//
//     final c1 = pow(k1 * L, 2);
//     final c2 = pow(k2 * L, 2);
//
//     double sumMu1 = 0, sumMu2 = 0;
//     double sumSigma1Sq = 0, sumSigma2Sq = 0, sumSigma12 = 0;
//
//     // Calculate means
//     for (int y = 0; y < height; y++) {
//       for (int x = 0; x < width; x++) {
//         final p1 = img.getLuminance(gray1.getPixel(x, y));
//         final p2 = img.getLuminance(gray2.getPixel(x, y));
//
//         sumMu1 += p1;
//         sumMu2 += p2;
//       }
//     }
//
//     final mu1 = sumMu1 / (width * height);
//     final mu2 = sumMu2 / (width * height);
//
//     // Calculate variances and covariance
//     for (int y = 0; y < height; y++) {
//       for (int x = 0; x < width; x++) {
//         final p1 = img.getLuminance(gray1.getPixel(x, y));
//         final p2 = img.getLuminance(gray2.getPixel(x, y));
//
//         sumSigma1Sq += pow(p1 - mu1, 2);
//         sumSigma2Sq += pow(p2 - mu2, 2);
//         sumSigma12 += (p1 - mu1) * (p2 - mu2);
//       }
//     }
//
//     final sigma1Sq = sumSigma1Sq / (width * height - 1);
//     final sigma2Sq = sumSigma2Sq / (width * height - 1);
//     final sigma12 = sumSigma12 / (width * height - 1);
//
//     // Calculate SSIM
//     final numerator = (2 * mu1 * mu2 + c1) * (2 * sigma12 + c2);
//     final denominator =
//         (pow(mu1, 2) + pow(mu2, 2) + c1) * (sigma1Sq + sigma2Sq + c2);
//
//     return numerator / denominator;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Advanced Image Comparison'),
//         backgroundColor: Colors.blue[700],
//       ),
//       body: Container(
//         padding: EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.blue[50]!, Colors.white],
//           ),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Card(
//                 elevation: 8,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(24.0),
//                   child: Column(
//                     children: [
//                       Text(
//                         'Image Comparison',
//                         style: TextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.blue[800],
//                         ),
//                       ),
//                       SizedBox(height: 20),
//                       ElevatedButton(
//                         onPressed: isLoading ? null : compareImages,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue[700],
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 30,
//                             vertical: 15,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: isLoading
//                             ? SizedBox(
//                                 width: 20,
//                                 height: 20,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2,
//                                 ),
//                               )
//                             : Text(
//                                 'Compare Images',
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                       ),
//                       SizedBox(height: 20),
//                       if (isLoading) ...[
//                         LinearProgressIndicator(
//                           backgroundColor: Colors.blue[100],
//                           color: Colors.blue[700],
//                         ),
//                         SizedBox(height: 16),
//                         Text(
//                           'Analyzing images...',
//                           style: TextStyle(color: Colors.blue[700]),
//                         ),
//                       ],
//                       if (isIdentical != null) ...[
//                         SizedBox(height: 20),
//                         Container(
//                           padding: EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: isIdentical!
//                                 ? Colors.green[50]
//                                 : Colors.blue[50],
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color: isIdentical! ? Colors.green : Colors.blue,
//                               width: 1,
//                             ),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(
//                                 isIdentical!
//                                     ? Icons.check_circle
//                                     : Icons.analytics,
//                                 color: isIdentical!
//                                     ? Colors.green
//                                     : Colors.blue,
//                               ),
//                               SizedBox(width: 10),
//                               Text(
//                                 isIdentical! ? 'IDENTICAL' : 'SIMILARITY',
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                   color: isIdentical!
//                                       ? Colors.green
//                                       : Colors.blue,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                       if (similarityPercentage != null) ...[
//                         SizedBox(height: 20),
//                         Text(
//                           'Similarity: ${(similarityPercentage! * 100).toStringAsFixed(2)}%',
//                           style: TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.blue[800],
//                           ),
//                         ),
//                         SizedBox(height: 10),
//                         LinearProgressIndicator(
//                           value: similarityPercentage,
//                           backgroundColor: Colors.grey[300],
//                           color: _getProgressColor(similarityPercentage!),
//                           minHeight: 12,
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                       ],
//                       if (comparisonResult.isNotEmpty) ...[
//                         SizedBox(height: 20),
//                         Text(
//                           comparisonResult,
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontStyle: FontStyle.italic,
//                             color: Colors.blue[800],
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//               ),
//               SizedBox(height: 30),
//               Text(
//                 'Note: This uses SSIM (Structural Similarity) for better comparison\nof images that show the same subject but with different styles.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.grey[600], fontSize: 14),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Color _getProgressColor(double value) {
//     if (value > 0.8) return Colors.green;
//     if (value > 0.5) return Colors.orange;
//     return Colors.red;
//   }
// }
//
// import 'dart:async';
// import 'dart:typed_data';
// import 'dart:math';
// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart' show rootBundle;
// import 'package:image/image.dart' as img;
// import 'package:imagecomparison/packages/face_compare_page.dart';
// import 'package:imagecomparison/packages/image.dart';
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Advanced Image Comparison',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
//       home: ImageComparisonScreen(),
//       // home: FaceComparePage(),
//     );
//   }
// }
// import 'dart:async';
// import 'dart:io';
// import 'dart:math';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:tensorflow_lite_flutter/tensorflow_lite_flutter.dart';
// import 'package:image/image.dart' as img;
//
// void main() => runApp(new App());
//
// class App extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(home: ImageComparisonApp());
//   }
// }
//
// class ImageComparisonApp extends StatefulWidget {
//   @override
//   _ImageComparisonAppState createState() => _ImageComparisonAppState();
// }
//
// class _ImageComparisonAppState extends State<ImageComparisonApp> {
//   File? _image1;
//   File? _image2;
//   double? _similarityScore;
//   bool _busy = false;
//   bool _modelLoaded = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadModel();
//   }
//
//   Future<void> _loadModel() async {
//     setState(() {
//       _busy = true;
//     });
//
//     try {
//       String? res = await Tflite.loadModel(
//         model: "assets/mobilenet_v1_1.0_224_quant.tflite",
//         labels: "assets/mobilenet_v1_1.0_224_labels.txt",
//       );
//       print("Model loaded: $res");
//       setState(() {
//         _modelLoaded = true;
//         _busy = false;
//       });
//     } on PlatformException catch (e) {
//       print('Failed to load model: $e');
//       setState(() {
//         _busy = false;
//       });
//     }
//   }
//
//   Future<void> pickImage(int imageNumber) async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//
//     if (image != null) {
//       setState(() {
//         if (imageNumber == 1) {
//           _image1 = File(image.path);
//         } else {
//           _image2 = File(image.path);
//         }
//         _similarityScore =
//             null; // Reset similarity score when new image is selected
//       });
//     }
//   }
//
//   Future<List<double>> _extractFeatures(File imageFile) async {
//     // Preprocess image
//     final imageBytes = await imageFile.readAsBytes();
//     img.Image? originalImage = img.decodeImage(imageBytes);
//
//     if (originalImage == null) {
//       throw Exception('Failed to decode image');
//     }
//
//     // Resize to 224x224 (MobileNet input size)
//     img.Image resizedImage = img.copyResize(
//       originalImage,
//       width: 224,
//       height: 224,
//     );
//
//     // Convert to float32 array and normalize
//     final inputBuffer = Float32List(1 * 224 * 224 * 3);
//     int pixelIndex = 0;
//
//     for (int y = 0; y < 224; y++) {
//       for (int x = 0; x < 224; x++) {
//         final pixel = resizedImage.getPixel(x, y);
//         inputBuffer[pixelIndex++] =
//             (pixel.r / 255.0); // Use pixel.r instead of img.getRed(pixel)
//         inputBuffer[pixelIndex++] =
//             (pixel.g / 255.0); // Use pixel.g instead of img.getGreen(pixel)
//         inputBuffer[pixelIndex++] =
//             (pixel.b / 255.0); // Use pixel.b instead of img.getBlue(pixel)
//       }
//     }
//
//     // Run inference
//     final output = await Tflite.runModelOnBinary(
//       binary: inputBuffer.buffer.asUint8List(),
//       numResults: 1000,
//     );
//
//     // Extract feature vector (use the confidence scores as features)
//     if (output != null && output.isNotEmpty) {
//       return output
//           .map((result) => (result["confidence"] as double?) ?? 0.0)
//           .toList();
//     }
//
//     return [];
//   }
//
//   double _cosineSimilarity(List<double> vectorA, List<double> vectorB) {
//     if (vectorA.isEmpty ||
//         vectorB.isEmpty ||
//         vectorA.length != vectorB.length) {
//       return 0.0;
//     }
//
//     double dotProduct = 0.0;
//     double normA = 0.0;
//     double normB = 0.0;
//
//     for (int i = 0; i < vectorA.length; i++) {
//       dotProduct += vectorA[i] * vectorB[i];
//       normA += vectorA[i] * vectorA[i];
//       normB += vectorB[i] * vectorB[i];
//     }
//
//     if (normA == 0 || normB == 0) {
//       return 0.0;
//     }
//
//     return dotProduct / (sqrt(normA) * sqrt(normB));
//   }
//
//   Future<void> compareImages() async {
//     if (_image1 == null || _image2 == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please select both images first')),
//       );
//       return;
//     }
//
//     setState(() {
//       _busy = true;
//     });
//
//     try {
//       final features1 = await _extractFeatures(_image1!);
//       final features2 = await _extractFeatures(_image2!);
//
//       if (features1.isEmpty || features2.isEmpty) {
//         throw Exception('Failed to extract features from images');
//       }
//
//       final similarity = _cosineSimilarity(features1, features2);
//
//       setState(() {
//         _similarityScore = similarity;
//         _busy = false;
//       });
//
//       _showComparisonResult(similarity);
//     } catch (e) {
//       print('Error comparing images: $e');
//       setState(() {
//         _busy = false;
//       });
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error comparing images: $e')));
//     }
//   }
//
//   void _showComparisonResult(double similarity) {
//     final threshold = 0.8; // Adjust this threshold as needed
//     final areSame = similarity >= threshold;
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(areSame ? 'Images are Similar' : 'Images are Different'),
//         content: Text(
//           'Similarity Score: ${(similarity * 100).toStringAsFixed(2)}%\n'
//           'Threshold: ${(threshold * 100).toStringAsFixed(0)}%\n\n'
//           'The images are ${areSame ? 'likely the same' : 'different'}.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildImagePlaceholder(int imageNumber, File? image) {
//     return Column(
//       children: [
//         Text(
//           'Image $imageNumber',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         SizedBox(height: 8),
//         GestureDetector(
//           onTap: () => pickImage(imageNumber),
//           child: Container(
//             width: 150,
//             height: 150,
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: image != null
//                 ? Image.file(image, fit: BoxFit.cover)
//                 : Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Image Comparison'),
//         backgroundColor: Colors.blue,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             if (!_modelLoaded)
//               Center(
//                 child: Column(
//                   children: [
//                     CircularProgressIndicator(),
//                     SizedBox(height: 16),
//                     Text('Loading model...'),
//                   ],
//                 ),
//               )
//             else
//               Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       _buildImagePlaceholder(1, _image1),
//                       _buildImagePlaceholder(2, _image2),
//                     ],
//                   ),
//                   SizedBox(height: 32),
//                   if (_busy)
//                     Column(
//                       children: [
//                         CircularProgressIndicator(),
//                         SizedBox(height: 16),
//                         Text('Comparing images...'),
//                       ],
//                     )
//                   else
//                     ElevatedButton(
//                       onPressed: compareImages,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 32,
//                           vertical: 16,
//                         ),
//                       ),
//                       child: Text(
//                         'Compare Images',
//                         style: TextStyle(fontSize: 18, color: Colors.white),
//                       ),
//                     ),
//                   if (_similarityScore != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 20),
//                       child: Column(
//                         children: [
//                           Text(
//                             'Similarity Score:',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Text(
//                             '${(_similarityScore! * 100).toStringAsFixed(2)}%',
//                             style: TextStyle(
//                               fontSize: 24,
//                               fontWeight: FontWeight.bold,
//                               color: _similarityScore! > 0.8
//                                   ? Colors.green
//                                   : _similarityScore! > 0.6
//                                   ? Colors.orange
//                                   : Colors.red,
//                             ),
//                           ),
//                           SizedBox(height: 8),
//                           Text(
//                             _similarityScore! > 0.8
//                                 ? 'Images are likely the same'
//                                 : _similarityScore! > 0.6
//                                 ? 'Images are somewhat similar'
//                                 : 'Images are different',
//                             style: TextStyle(
//                               fontSize: 14,
//                               fontStyle: FontStyle.italic,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                 ],
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     Tflite.close();
//     super.dispose();
//   }
// }
// import 'dart:async';
// import 'dart:io';
// import 'dart:math';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:image/image.dart' as img;
//
// void main() => runApp(new App());
//
// class App extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(home: ImageComparisonApp());
//   }
// }
//
// class ImageComparisonApp extends StatefulWidget {
//   @override
//   _ImageComparisonAppState createState() => _ImageComparisonAppState();
// }
//
// class _ImageComparisonAppState extends State<ImageComparisonApp> {
//   File? _image1;
//   File? _image2;
//   double? _similarityScore;
//   bool _busy = false;
//
//   Future<void> pickImage(int imageNumber) async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//
//     if (image != null) {
//       setState(() {
//         if (imageNumber == 1) {
//           _image1 = File(image.path);
//         } else {
//           _image2 = File(image.path);
//         }
//         _similarityScore =
//             null; // Reset similarity score when new image is selected
//       });
//     }
//   }
//
//   Future<List<int>> _getImagePixels(File imageFile, {int size = 64}) async {
//     final imageBytes = await imageFile.readAsBytes();
//     img.Image? originalImage = img.decodeImage(imageBytes);
//
//     if (originalImage == null) {
//       throw Exception('Failed to decode image');
//     }
//
//     // Resize to smaller size for faster processing
//     img.Image resizedImage = img.copyResize(
//       originalImage,
//       width: size,
//       height: size,
//     );
//
//     // Convert to grayscale and extract pixel values
//     List<int> pixels = [];
//
//     for (int y = 0; y < size; y++) {
//       for (int x = 0; x < size; x++) {
//         final pixel = resizedImage.getPixel(x, y);
//         // Convert to grayscale using standard formula
//         int gray = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b)
//             .round();
//         pixels.add(gray);
//       }
//     }
//
//     return pixels;
//   }
//
//   Future<List<double>> _extractFeatures(File imageFile) async {
//     // Get grayscale pixels
//     final pixels = await _getImagePixels(imageFile, size: 32);
//
//     // Simple feature extraction - use pixel intensities as features
//     return pixels.map((pixel) => pixel / 255.0).toList();
//   }
//
//   double _cosineSimilarity(List<double> vectorA, List<double> vectorB) {
//     if (vectorA.isEmpty ||
//         vectorB.isEmpty ||
//         vectorA.length != vectorB.length) {
//       return 0.0;
//     }
//
//     double dotProduct = 0.0;
//     double normA = 0.0;
//     double normB = 0.0;
//
//     for (int i = 0; i < vectorA.length; i++) {
//       dotProduct += vectorA[i] * vectorB[i];
//       normA += vectorA[i] * vectorA[i];
//       normB += vectorB[i] * vectorB[i];
//     }
//
//     if (normA == 0 || normB == 0) {
//       return 0.0;
//     }
//
//     return dotProduct / (sqrt(normA) * sqrt(normB));
//   }
//
//   double _euclideanDistanceSimilarity(
//     List<double> vectorA,
//     List<double> vectorB,
//   ) {
//     if (vectorA.isEmpty ||
//         vectorB.isEmpty ||
//         vectorA.length != vectorB.length) {
//       return 0.0;
//     }
//
//     double sumSquares = 0.0;
//     for (int i = 0; i < vectorA.length; i++) {
//       double diff = vectorA[i] - vectorB[i];
//       sumSquares += diff * diff;
//     }
//
//     double distance = sqrt(sumSquares);
//     // Convert distance to similarity (closer to 0 distance = higher similarity)
//     return 1.0 / (1.0 + distance);
//   }
//
//   double _structuralSimilarity(List<double> vectorA, List<double> vectorB) {
//     if (vectorA.isEmpty ||
//         vectorB.isEmpty ||
//         vectorA.length != vectorB.length) {
//       return 0.0;
//     }
//
//     // Simple structural similarity using mean and standard deviation
//     double meanA = vectorA.reduce((a, b) => a + b) / vectorA.length;
//     double meanB = vectorB.reduce((a, b) => a + b) / vectorB.length;
//
//     double varA = 0.0;
//     double varB = 0.0;
//     double covar = 0.0;
//
//     for (int i = 0; i < vectorA.length; i++) {
//       varA += pow(vectorA[i] - meanA, 2);
//       varB += pow(vectorB[i] - meanB, 2);
//       covar += (vectorA[i] - meanA) * (vectorB[i] - meanB);
//     }
//
//     varA /= vectorA.length;
//     varB /= vectorB.length;
//     covar /= vectorA.length;
//
//     // SSIM formula components
//     num c1 = pow(0.01, 2);
//     num c2 = pow(0.03, 2);
//
//     double numerator = (2 * meanA * meanB + c1) * (2 * covar + c2);
//     double denominator =
//         (pow(meanA, 2) + pow(meanB, 2) + c1) * (varA + varB + c2);
//
//     return numerator / denominator;
//   }
//
//   Future<void> compareImages() async {
//     if (_image1 == null || _image2 == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Please select both images first')),
//       );
//       return;
//     }
//
//     setState(() {
//       _busy = true;
//     });
//
//     try {
//       final features1 = await _extractFeatures(_image1!);
//       final features2 = await _extractFeatures(_image2!);
//
//       if (features1.isEmpty || features2.isEmpty) {
//         throw Exception('Failed to extract features from images');
//       }
//
//       // Use multiple similarity metrics for better accuracy
//       final cosineSim = _cosineSimilarity(features1, features2);
//       final euclideanSim = _euclideanDistanceSimilarity(features1, features2);
//       final structuralSim = _structuralSimilarity(features1, features2);
//
//       // Weighted average of different similarity measures
//       final similarity =
//           (cosineSim * 0.4 + euclideanSim * 0.3 + structuralSim * 0.3);
//
//       setState(() {
//         _similarityScore = similarity;
//         _busy = false;
//       });
//
//       _showComparisonResult(similarity);
//     } catch (e) {
//       print('Error comparing images: $e');
//       setState(() {
//         _busy = false;
//       });
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error comparing images: $e')));
//     }
//   }
//
//   void _showComparisonResult(double similarity) {
//     final threshold = 0.7; // Adjust this threshold as needed
//     final areSame = similarity >= threshold;
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(areSame ? 'Images are Similar' : 'Images are Different'),
//         content: Text(
//           'Similarity Score: ${(similarity * 100).toStringAsFixed(2)}%\n'
//           'Threshold: ${(threshold * 100).toStringAsFixed(0)}%\n\n'
//           'The images are ${areSame ? 'likely the same' : 'different'}.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildImagePlaceholder(int imageNumber, File? image) {
//     return Column(
//       children: [
//         Text(
//           'Image $imageNumber',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         SizedBox(height: 8),
//         GestureDetector(
//           onTap: () => pickImage(imageNumber),
//           child: Container(
//             width: 150,
//             height: 150,
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: image != null
//                 ? Image.file(image, fit: BoxFit.cover)
//                 : Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Image Comparison'),
//         backgroundColor: Colors.blue,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildImagePlaceholder(1, _image1),
//                 _buildImagePlaceholder(2, _image2),
//               ],
//             ),
//             SizedBox(height: 32),
//             if (_busy)
//               Column(
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 16),
//                   Text('Comparing images...'),
//                 ],
//               )
//             else
//               ElevatedButton(
//                 onPressed: compareImages,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blue,
//                   padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//                 ),
//                 child: Text(
//                   'Compare Images',
//                   style: TextStyle(fontSize: 18, color: Colors.white),
//                 ),
//               ),
//             if (_similarityScore != null)
//               Padding(
//                 padding: const EdgeInsets.only(top: 20),
//                 child: Column(
//                   children: [
//                     Text(
//                       'Similarity Score:',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text(
//                       '${(_similarityScore! * 100).toStringAsFixed(2)}%',
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: _similarityScore! > 0.7
//                             ? Colors.green
//                             : _similarityScore! > 0.5
//                             ? Colors.orange
//                             : Colors.red,
//                       ),
//                     ),
//                     SizedBox(height: 8),
//                     Text(
//                       _similarityScore! > 0.7
//                           ? 'Images are likely the same'
//                           : _similarityScore! > 0.5
//                           ? 'Images are somewhat similar'
//                           : 'Images are different',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontStyle: FontStyle.italic,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

void main() => runApp(new App());

class App extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: ImageComparisonApp());
  }
}

class ImageComparisonApp extends StatefulWidget {
  @override
  _ImageComparisonAppState createState() => _ImageComparisonAppState();
}

class _ImageComparisonAppState extends State<ImageComparisonApp> {
  File? _image1;
  File? _image2;
  double? _similarityScore;
  bool _busy = false;

  Future<void> pickImage(int imageNumber) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        if (imageNumber == 1) {
          _image1 = File(image.path);
        } else {
          _image2 = File(image.path);
        }
        _similarityScore = null;
      });
    }
  }

  Future<List<double>> _extractFeatures(File imageFile, {int size = 64}) async {
    final imageBytes = await imageFile.readAsBytes();
    img.Image? originalImage = img.decodeImage(imageBytes);

    if (originalImage == null) {
      throw Exception('Failed to decode image');
    }

    // Resize to consistent size
    img.Image resizedImage = img.copyResize(
      originalImage,
      width: size,
      height: size,
    );

    // Convert to grayscale and extract pixel values
    List<double> features = [];

    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        final pixel = resizedImage.getPixel(x, y);
        // Convert to grayscale using standard formula
        double gray =
            (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b) / 255.0;
        features.add(gray);
      }
    }

    return features;
  }

  Future<List<double>> _extractHistogramFeatures(
    File imageFile, {
    int size = 64,
    int bins = 16,
  }) async {
    final imageBytes = await imageFile.readAsBytes();
    img.Image? originalImage = img.decodeImage(imageBytes);

    if (originalImage == null) {
      throw Exception('Failed to decode image');
    }

    img.Image resizedImage = img.copyResize(
      originalImage,
      width: size,
      height: size,
    );

    // Create histogram bins
    List<int> histogram = List<int>.filled(bins, 0);

    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        final pixel = resizedImage.getPixel(x, y);
        double gray = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b);
        int bin = (gray / (256 / bins)).clamp(0, bins - 1).toInt();
        histogram[bin]++;
      }
    }

    // Normalize histogram
    int totalPixels = size * size;
    return histogram.map((count) => count / totalPixels).toList();
  }

  double _cosineSimilarity(List<double> vectorA, List<double> vectorB) {
    if (vectorA.isEmpty ||
        vectorB.isEmpty ||
        vectorA.length != vectorB.length) {
      return 0.0;
    }

    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;

    for (int i = 0; i < vectorA.length; i++) {
      dotProduct += vectorA[i] * vectorB[i];
      normA += vectorA[i] * vectorA[i];
      normB += vectorB[i] * vectorB[i];
    }

    if (normA == 0 || normB == 0) {
      return 0.0;
    }

    return dotProduct / (sqrt(normA) * sqrt(normB));
  }

  double _euclideanDistanceSimilarity(
    List<double> vectorA,
    List<double> vectorB,
  ) {
    if (vectorA.isEmpty ||
        vectorB.isEmpty ||
        vectorA.length != vectorB.length) {
      return 0.0;
    }

    double sumSquares = 0.0;
    for (int i = 0; i < vectorA.length; i++) {
      double diff = vectorA[i] - vectorB[i];
      sumSquares += diff * diff;
    }

    double distance = sqrt(sumSquares);
    return 1.0 / (1.0 + distance);
  }

  double _histogramIntersection(List<double> histA, List<double> histB) {
    if (histA.isEmpty || histB.isEmpty || histA.length != histB.length) {
      return 0.0;
    }

    double intersection = 0.0;
    for (int i = 0; i < histA.length; i++) {
      intersection += min(histA[i], histB[i]);
    }

    return intersection;
  }

  Future<void> compareImages() async {
    if (_image1 == null || _image2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select both images first')),
      );
      return;
    }

    setState(() {
      _busy = true;
    });

    try {
      // Extract multiple types of features
      final pixelFeatures1 = await _extractFeatures(_image1!);
      final pixelFeatures2 = await _extractFeatures(_image2!);

      final histFeatures1 = await _extractHistogramFeatures(_image1!);
      final histFeatures2 = await _extractHistogramFeatures(_image2!);

      // Calculate multiple similarity measures
      final pixelCosineSim = _cosineSimilarity(pixelFeatures1, pixelFeatures2);
      final pixelEuclideanSim = _euclideanDistanceSimilarity(
        pixelFeatures1,
        pixelFeatures2,
      );
      final histogramSim = _histogramIntersection(histFeatures1, histFeatures2);

      // Weighted combination of different similarity measures
      final similarity =
          (pixelCosineSim * 0.3 + pixelEuclideanSim * 0.3 + histogramSim * 0.4);

      setState(() {
        _similarityScore = similarity;
        _busy = false;
      });

      _showComparisonResult(similarity);
    } catch (e) {
      print('Error comparing images: $e');
      setState(() {
        _busy = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error comparing images: $e')));
    }
  }

  void _showComparisonResult(double similarity) {
    final threshold = 0.7;
    final areSame = similarity >= threshold;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(areSame ? 'Images are Similar' : 'Images are Different'),
        content: Text(
          'Similarity Score: ${(similarity * 100).toStringAsFixed(2)}%\n'
          'Threshold: ${(threshold * 100).toStringAsFixed(0)}%\n\n'
          'The images are ${areSame ? 'likely the same' : 'different'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(int imageNumber, File? image) {
    return Column(
      children: [
        Text(
          'Image $imageNumber',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () => pickImage(imageNumber),
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: image != null
                ? Image.file(image, fit: BoxFit.cover)
                : Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Image Comparison'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildImagePlaceholder(1, _image1),
                _buildImagePlaceholder(2, _image2),
              ],
            ),
            SizedBox(height: 32),
            if (_busy)
              Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Comparing images...'),
                ],
              )
            else
              ElevatedButton(
                onPressed: compareImages,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text(
                  'Compare Images',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            if (_similarityScore != null)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(
                  children: [
                    Text(
                      'Similarity Score:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${(_similarityScore! * 100).toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _similarityScore! > 0.7
                            ? Colors.green
                            : _similarityScore! > 0.5
                            ? Colors.orange
                            : Colors.red,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _similarityScore! > 0.7
                          ? 'Images are likely the same'
                          : _similarityScore! > 0.5
                          ? 'Images are somewhat similar'
                          : 'Images are different',
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
