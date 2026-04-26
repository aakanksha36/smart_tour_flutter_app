import 'dart:math' as math;
import 'package:flutter/material.dart';

class ImageTransformer extends StatefulWidget {
  final String imageUrl;

  const ImageTransformer({super.key, required this.imageUrl});

  @override
  State<ImageTransformer> createState() => _ImageTransformerState();
}

class _ImageTransformerState extends State<ImageTransformer> {
  double translateX = 0;
  double translateY = 0;
  double scale = 1.0;
  double rotation = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Preview Destination Image',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..translate(translateX, translateY)
                ..scale(scale)
                ..rotateZ(rotation * math.pi / 180),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  widget.imageUrl,
                  width: 150,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 150,
                      height: 150,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image, size: 50),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildSlider('Translate X', translateX, -100, 100, (value) => setState(() => translateX = value)),
        _buildSlider('Translate Y', translateY, -100, 100, (value) => setState(() => translateY = value)),
        _buildSlider('Scale', scale, 0.5, 2.0, (value) => setState(() => scale = value)),
        _buildSlider('Rotation', rotation, 0, 360, (value) => setState(() => rotation = value)),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              translateX = 0;
              translateY = 0;
              scale = 1.0;
              rotation = 0;
            });
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Reset'),
        ),
      ],
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(1)}'),
        Slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}