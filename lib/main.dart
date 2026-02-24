import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:gal/gal.dart';
import 'package:flex_color_picker/flex_color_picker.dart';

void main() => runApp(MaterialApp(
  // 1. Force Dark Theme
  theme: ThemeData.dark(useMaterial3: true),
  home: const QRGenerator(),
  debugShowCheckedModeBanner: false,
));

class QRGenerator extends StatefulWidget {
  const QRGenerator({super.key});

  @override
  State<QRGenerator> createState() => _QRGeneratorState();
}

class _QRGeneratorState extends State<QRGenerator> {
  final controller = TextEditingController();
  final screenshotController = ScreenshotController();

  Color fgColor = Colors.black; // Changed default for dark theme
  Color bgColor = Colors.white;

  Future<void> _saveQRCode() async {
    final Uint8List? image = await screenshotController.capture(pixelRatio: 3.0);
    if (image != null) {
      await Gal.putImageBytes(image);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to Gallery!')),
        );
      }
    }
  }

  // Helper to open the advanced color picker
  Future<void> _pickColor(bool isForeground) async {
    Color selectedColor = isForeground ? fgColor : bgColor;

    final Color newColor = await showColorPickerDialog(
      context,
      selectedColor,
      title: Text(isForeground ? 'QR Foreground' : 'QR Background'),
      width: 40,
      height: 40,
      spacing: 10,
      runSpacing: 10,
      borderRadius: 20,
      wheelDiameter: 165,
      enableOpacity: false,
      showColorCode: true,
      pickersEnabled: const <ColorPickerType, bool>{
        ColorPickerType.both: true,
        ColorPickerType.primary: true,
        ColorPickerType.accent: true,
        ColorPickerType.wheel: true,
      },
    );

    setState(() {
      if (isForeground) {
        fgColor = newColor;
      } else {
        bgColor = newColor;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Generator'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Enter URL or Text',
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => setState(() {}),
            ),
            const SizedBox(height: 30),

            // The QR Preview
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              clipBehavior: Clip.antiAlias,
              child: Screenshot(
                controller: screenshotController,
                child: Container(
                  color: bgColor,
                  padding: const EdgeInsets.all(20),
                  child: QrImageView(
                    data: controller.text.isEmpty ? "Hello World" : controller.text,
                    version: QrVersions.auto,
                    size: 240.0,
                    foregroundColor: fgColor,
                    errorCorrectionLevel: QrErrorCorrectLevel.H,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Palette Selectors
            Row(
              children: [
                Expanded(child: _colorTile("Foreground", fgColor, () => _pickColor(true))),
                const SizedBox(width: 15),
                Expanded(child: _colorTile("Background", bgColor, () => _pickColor(false))),
              ],
            ),

            const SizedBox(height: 40),

            ElevatedButton.icon(
              onPressed: _saveQRCode,
              icon: const Icon(Icons.save_alt),
              label: const Text('Export High-Res Image'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorTile(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white24),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color, radius: 12),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}