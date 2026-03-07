import 'package:flutter/foundation.dart';

import 'package:image/image.dart' as img;
import '../constants/app_constants.dart';

/// Utility class for image preprocessing (resize, normalize, compress).
class ImageUtils {
  ImageUtils._();

  /// Decode, resize and normalize an image in a background isolate.
  /// Returns a [Float32List] suitable for TFLite model input.
  static Future<Float32List> preprocessForModel(Uint8List imageBytes) async {
    return compute(_processImage, imageBytes);
  }

  /// Compress an image to reduce upload size (runs in isolate).
  static Future<Uint8List> compressImage(Uint8List imageBytes,
      {int quality = AppConstants.imageQuality}) async {
    return compute(
      (args) => _compressImageSync(args[0] as Uint8List, args[1] as int),
      [imageBytes, quality],
    );
  }

  // ── Isolate-safe static functions ──

  static Float32List _processImage(Uint8List bytes) {
    final original = img.decodeImage(bytes);
    if (original == null) {
      throw Exception('Unable to decode image');
    }

    final resized = img.copyResize(
      original,
      width: AppConstants.modelInputSize,
      height: AppConstants.modelInputSize,
      interpolation: img.Interpolation.linear,
    );

    final inputSize = AppConstants.modelInputSize;
    final Float32List normalizedPixels =
        Float32List(1 * inputSize * inputSize * 3);

    int pixelIndex = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        normalizedPixels[pixelIndex++] = pixel.r / 255.0;
        normalizedPixels[pixelIndex++] = pixel.g / 255.0;
        normalizedPixels[pixelIndex++] = pixel.b / 255.0;
      }
    }

    return normalizedPixels;
  }

  static Uint8List _compressImageSync(Uint8List bytes, int quality) {
    final original = img.decodeImage(bytes);
    if (original == null) return bytes;

    img.Image resized = original;
    if (original.width > AppConstants.maxImageWidth) {
      resized = img.copyResize(original, width: AppConstants.maxImageWidth);
    }

    return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
  }
}
