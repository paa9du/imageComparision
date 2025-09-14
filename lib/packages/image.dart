import 'dart:async';
import 'dart:typed_data';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;

class ImageComparisonScreen extends StatefulWidget {
  @override
  _ImageComparisonScreenState createState() => _ImageComparisonScreenState();
}

class _ImageComparisonScreenState extends State<ImageComparisonScreen> {
  bool? isIdentical;
  double? similarityPercentage;
  bool isLoading = false;
  String comparisonResult = '';
  String image1Path = 'assets/images/ntrimage5.jpg';
  String image2Path = 'assets/images/ntrimage6.jpg';
  ui.Image? flutterImage1;
  ui.Image? flutterImage2;

  @override
  void initState() {
    super.initState();
    // Load images when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadImages();
    });
  }

  Future<void> loadImages() async {
    try {
      final image1 = await loadUiImage(image1Path);
      final image2 = await loadUiImage(image2Path);
      setState(() {
        flutterImage1 = image1;
        flutterImage2 = image2;
      });
    } catch (e) {
      print("Error loading images for display: $e");
    }
  }

  Future<ui.Image> loadUiImage(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();
    final Completer<ui.Image> completer = Completer();
    ui.decodeImageFromList(bytes, (ui.Image img) {
      return completer.complete(img);
    });
    return completer.future;
  }

  Future<void> compareImages() async {
    setState(() {
      isLoading = true;
      isIdentical = null;
      similarityPercentage = null;
      comparisonResult = '';
    });

    try {
      // Load and decode images
      final img1 = await loadImage(image1Path);
      final img2 = await loadImage(image2Path);

      if (img1 == null || img2 == null) {
        setState(() {
          isLoading = false;
          comparisonResult = 'Error: Could not load images';
        });
        return;
      }

      // Binary comparison (exact match)
      bool identical = await compareImagesBinary(img1, img2);

      // Calculate similarity percentage using SSIM
      double similarity = await calculateSSIM(img1, img2);

      setState(() {
        isIdentical = identical;
        similarityPercentage = similarity;
        isLoading = false;

        if (identical) {
          comparisonResult = 'Images are identical';
        } else if (similarity > 0.8) {
          comparisonResult = 'Images show the same person/object';
        } else if (similarity > 0.5) {
          comparisonResult = 'Images are somewhat similar';
        } else {
          comparisonResult = 'Images are different';
        }
      });

      print("Images identical? $identical");
      print("SSIM Similarity: ${(similarity * 100).toStringAsFixed(2)}%");
    } catch (e) {
      setState(() {
        isLoading = false;
        comparisonResult = 'Error: ${e.toString()}';
      });
      print("Error comparing images: $e");
    }
  }

  Future<img.Image?> loadImage(String path) async {
    try {
      final data = await rootBundle.load(path);
      final bytes = data.buffer.asUint8List();
      return img.decodeImage(bytes);
    } catch (e) {
      print("Error loading image: $e");
      return null;
    }
  }

  Future<bool> compareImagesBinary(img.Image img1, img.Image img2) async {
    // Compare dimensions
    if (img1.width != img2.width || img1.height != img2.height) {
      return false;
    }

    // Compare pixels
    for (int y = 0; y < img1.height; y++) {
      for (int x = 0; x < img1.width; x++) {
        if (img1.getPixel(x, y) != img2.getPixel(x, y)) {
          return false;
        }
      }
    }

    return true; // Images are identical
  }

  // Calculate Structural Similarity Index (SSIM)
  Future<double> calculateSSIM(img.Image img1, img.Image img2) async {
    // Resize images to same dimensions if needed
    final width = min(img1.width, img2.width);
    final height = min(img1.height, img2.height);

    if (img1.width != width || img1.height != height) {
      img1 = img.copyResize(img1, width: width, height: height);
    }

    if (img2.width != width || img2.height != height) {
      img2 = img.copyResize(img2, width: width, height: height);
    }

    // Convert to grayscale for simpler comparison
    final gray1 = img.grayscale(img1);
    final gray2 = img.grayscale(img2);

    // Constants for SSIM calculation
    const double k1 = 0.01;
    const double k2 = 0.03;
    const double L = 255; // Maximum pixel value

    final c1 = pow(k1 * L, 2);
    final c2 = pow(k2 * L, 2);

    double sumMu1 = 0, sumMu2 = 0;
    double sumSigma1Sq = 0, sumSigma2Sq = 0, sumSigma12 = 0;

    // Calculate means
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final p1 = img.getLuminance(gray1.getPixel(x, y));
        final p2 = img.getLuminance(gray2.getPixel(x, y));

        sumMu1 += p1;
        sumMu2 += p2;
      }
    }

    final mu1 = sumMu1 / (width * height);
    final mu2 = sumMu2 / (width * height);

    // Calculate variances and covariance
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final p1 = img.getLuminance(gray1.getPixel(x, y));
        final p2 = img.getLuminance(gray2.getPixel(x, y));

        sumSigma1Sq += pow(p1 - mu1, 2);
        sumSigma2Sq += pow(p2 - mu2, 2);
        sumSigma12 += (p1 - mu1) * (p2 - mu2);
      }
    }

    final sigma1Sq = sumSigma1Sq / (width * height - 1);
    final sigma2Sq = sumSigma2Sq / (width * height - 1);
    final sigma12 = sumSigma12 / (width * height - 1);

    // Calculate SSIM
    final numerator = (2 * mu1 * mu2 + c1) * (2 * sigma12 + c2);
    final denominator =
        (pow(mu1, 2) + pow(mu2, 2) + c1) * (sigma1Sq + sigma2Sq + c2);

    return numerator / denominator;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Advanced Image Comparison'),
        backgroundColor: Colors.blue[700],
      ),
      body: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: Center(
          child: ListView(
            children: [
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Text(
                        'Image Comparison',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                      SizedBox(height: 20),

                      // Display images side by side
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(
                            children: [
                              Text(
                                'Image 1',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: flutterImage1 != null
                                    ? RawImage(
                                  image: flutterImage1,
                                  fit: BoxFit.cover,
                                )
                                    : Center(
                                  child: Icon(
                                    Icons.image,
                                    size: 50,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                'Image 2',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: flutterImage2 != null
                                    ? RawImage(
                                  image: flutterImage2,
                                  fit: BoxFit.cover,
                                )
                                    : Center(
                                  child: Icon(
                                    Icons.image,
                                    size: 50,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: isLoading ? null : compareImages,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          padding: EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          'Compare Images',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      SizedBox(height: 20),
                      if (isLoading) ...[
                        LinearProgressIndicator(
                          backgroundColor: Colors.blue[100],
                          color: Colors.blue[700],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Analyzing images...',
                          style: TextStyle(color: Colors.blue[700]),
                        ),
                      ],
                      if (isIdentical != null) ...[
                        SizedBox(height: 20),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isIdentical!
                                ? Colors.green[50]
                                : Colors.blue[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isIdentical! ? Colors.green : Colors.blue,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isIdentical!
                                    ? Icons.check_circle
                                    : Icons.analytics,
                                color: isIdentical!
                                    ? Colors.green
                                    : Colors.blue,
                              ),
                              SizedBox(width: 10),
                              Text(
                                isIdentical! ? 'IDENTICAL' : 'SIMILARITY',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isIdentical!
                                      ? Colors.green
                                      : Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (similarityPercentage != null) ...[
                        SizedBox(height: 20),
                        Text(
                          'Similarity: ${(similarityPercentage! * 100).toStringAsFixed(2)}%',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                        SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: similarityPercentage,
                          backgroundColor: Colors.grey[300],
                          color: _getProgressColor(similarityPercentage!),
                          minHeight: 12,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                      if (comparisonResult.isNotEmpty) ...[
                        SizedBox(height: 20),
                        Text(
                          comparisonResult,
                          style: TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: Colors.blue[800],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Note: This uses SSIM (Structural Similarity) for better comparison\nof images that show the same subject but with different styles.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getProgressColor(double value) {
    if (value > 0.8) return Colors.green;
    if (value > 0.5) return Colors.orange;
    return Colors.red;
  }
}
