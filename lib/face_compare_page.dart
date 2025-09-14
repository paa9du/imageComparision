// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'face_verification_service.dart';
//
// class FaceComparePage extends StatefulWidget {
//   const FaceComparePage({Key? key}) : super(key: key);
//   @override
//   State<FaceComparePage> createState() => _FaceComparePageState();
// }
//
// class _FaceComparePageState extends State<FaceComparePage> {
//   File? _img1, _img2;
//   String _result = "Pick two images to compare";
//   final ImagePicker _picker = ImagePicker();
//
//   @override
//   void initState() {
//     super.initState();
//     FaceVerificationService.init();
//   }
//
//   Future<void> _pickImage(int n) async {
//     final x = await _picker.pickImage(source: ImageSource.gallery);
//     if (x != null)
//       setState(() => n == 1 ? _img1 = File(x.path) : _img2 = File(x.path));
//   }
//
//   Future<void> _compareFaces() async {
//     if (_img1 == null || _img2 == null) return;
//     bool same = await FaceVerificationService.compareFaces(_img1!, _img2!);
//     double score = await FaceVerificationService.getSimilarity(_img1!, _img2!);
//     setState(
//       () => _result = same
//           ? "✅ Same person! (Score: ${score.toStringAsFixed(2)})"
//           : "❌ Different persons (Score: ${score.toStringAsFixed(2)})",
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Face Comparison")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: _img1 != null
//                       ? Image.file(_img1!, height: 150)
//                       : Container(height: 150, color: Colors.grey[300]),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _img2 != null
//                       ? Image.file(_img2!, height: 150)
//                       : Container(height: 150, color: Colors.grey[300]),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 ElevatedButton(
//                   onPressed: () => _pickImage(1),
//                   child: const Text("Pick Image 1"),
//                 ),
//                 ElevatedButton(
//                   onPressed: () => _pickImage(2),
//                   child: const Text("Pick Image 2"),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _compareFaces,
//               child: const Text("Compare"),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               _result,
//               textAlign: TextAlign.center,
//               style: const TextStyle(fontSize: 16),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
