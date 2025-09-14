import 'dart:io';
import 'package:flutter/material.dart';
import '../services/face_mlkit_service.dart';

class FaceComparePage extends StatefulWidget {
  const FaceComparePage({super.key});

  @override
  State<FaceComparePage> createState() => _FaceComparePageState();
}

class _FaceComparePageState extends State<FaceComparePage> {
  String result = "Click Compare to check similarity";

  Future<void> _compare() async {
    final file1 = await FaceMLKitService.copyAssetToFile(
      "assets/images/ntrface1.webp",
      "img1.jpg",
    );
    final file2 = await FaceMLKitService.copyAssetToFile(
      "assets/images/ntrface2.webp",
      "img2.jpg",
    );

    final same = await FaceMLKitService.compareFaces(
      file1,
      file2,
      threshold: 50,
    );

    setState(() {
      result = same ? "✅ Same Person Detected" : "❌ Different Persons Detected";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ML Kit Face Compare")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Image.asset("assets/images/ntrface1.webp", width: 120),
              Image.asset("assets/images/ntrface2.webp", width: 120),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _compare,
            child: const Text("Compare Faces"),
          ),
          const SizedBox(height: 20),
          Text(result, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}
