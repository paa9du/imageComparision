// import 'dart:io';
// import 'dart:math';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:image/image.dart' as img;
// import 'package:flutter/services.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';
//
// class FaceComparePage extends StatefulWidget {
//   const FaceComparePage({super.key});
//
//   @override
//   State<FaceComparePage> createState() => _FaceComparePageState();
// }
//
// class _FaceComparePageState extends State<FaceComparePage> {
//   String _result = "Click Compare";
//
//   Future<void> _compareFaces() async {
//     final file1 = File('assets/images/image1.jpg');
//     final file2 = File('assets/images/image3.jpg');
//
//     final isSame = await FaceNetService.compareFaces(file1, file2);
//
//     setState(() {
//       _result = isSame ? "✅ Same Person" : "❌ Different Person";
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("FaceNet Flutter Demo")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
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
// class FaceNetService {
//   static late Interpreter _interpreter;
//
//   static Future<void> _loadModel() async {
//     _interpreter = await Interpreter.fromAsset('assets/models/facenet.tflite');
//   }
//
//   static Future<img.Image> _fileToImage(File file) async {
//     final bytes = await file.readAsBytes();
//     final image = img.decodeImage(bytes);
//     if (image == null) throw Exception("Cannot decode image");
//     return image;
//   }
//
//   static Float32List _preprocess(img.Image image) {
//     final resized = img.copyResize(image, width: 160, height: 160);
//     final input = Float32List(1 * 160 * 160 * 3);
//     int index = 0;
//     for (int y = 0; y < 160; y++) {
//       for (int x = 0; x < 160; x++) {
//         final pixel = resized.getPixel(x, y);
//         input[index++] = (img.getRed(pixel) - 127.5) / 128.0;
//         input[index++] = (img.getGreen(pixel) - 127.5) / 128.0;
//         input[index++] = (img.getBlue(pixel) - 127.5) / 128.0;
//       }
//     }
//     return input;
//   }
//
//
//   static Future<List<double>> _getEmbedding(File file) async {
//     if (_interpreter == null) await _loadModel();
//
//     final image = await _fileToImage(file);
//     final input = _preprocess(image).reshape([1, 160, 160, 3]);
//     final output = List.filled(1 * 128, 0.0).reshape([1, 128]);
//
//     _interpreter.run(input, output);
//
//     return List<double>.from(output[0]);
//   }
//
//   static double _euclideanDistance(List<double> a, List<double> b) {
//     double sum = 0.0;
//     for (int i = 0; i < a.length; i++) {
//       sum += pow(a[i] - b[i], 2);
//     }
//     return sqrt(sum);
//   }
//
//   static Future<bool> compareFaces(
//     File file1,
//     File file2, {
//     double threshold = 0.8,
//   }) async {
//     final emb1 = await _getEmbedding(file1);
//     final emb2 = await _getEmbedding(file2);
//
//     final distance = _euclideanDistance(emb1, emb2);
//     print("Distance: $distance");
//
//     return distance < threshold;
//   }
// }
//
// extension ListReshape<T> on List<T> {
//   List<List<T>> reshape(List<int> dims) {
//     if (dims.length != 2) throw Exception("Only 2D reshape supported");
//     final rows = dims[0], cols = dims[1];
//     final result = List.generate(rows, (_) => List.filled(cols, this[0]));
//     int k = 0;
//     for (int i = 0; i < rows; i++) {
//       for (int j = 0; j < cols; j++) {
//         result[i][j] = this[k++];
//       }
//     }
//     return result;
//   }
// }
