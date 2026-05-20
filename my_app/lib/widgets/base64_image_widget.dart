import 'package:flutter/material.dart';
import 'dart:convert';

// This is our Custom widget that decodes Base64 on the fly!
class Base64ImageWidget extends StatelessWidget {
  final String base64String;
  final double? width;
  final double? height;
  final BoxFit fit;

  Base64ImageWidget({
    required this.base64String, 
    this.width, 
    this.height, 
    this.fit = BoxFit.cover
  });

  @override
  Widget build(BuildContext context) {
    if (base64String.isEmpty) {
      return Icon(Icons.image, size: width ?? 50);
    }
    try {
      return Image.memory(
        base64Decode(base64String),
        width: width,
        height: height,
        fit: fit,
      );
    } catch (e) {
      return Icon(Icons.broken_image, size: width ?? 50);
    }
  }
}
