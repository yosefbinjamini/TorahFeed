import 'dart:math';
import 'package:flutter/material.dart';

class ColorUtils {
  static final Random _random = Random();

  // Generate a random pastel-like color
  static Color generateRandomColor() {
    return Color.fromARGB(
      255,
      150 + _random.nextInt(100), // R: 150-250 (Light)
      150 + _random.nextInt(100), // G: 150-250
      150 + _random.nextInt(100), // B: 150-250
    );
  }

  // Ensure text contrast
  static Color getContrastTextColor(Color backgroundColor) {
    if (ThemeData.estimateBrightnessForColor(backgroundColor) == Brightness.dark) {
      return Colors.white;
    }
    return Colors.black87;
  }
}
