import 'package:flutter/material.dart';
// import 'package:gallery_saver/gallery_saver.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
// import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'dart:io';
import 'dart:typed_data';
import '../widgets/draggable_text_widget.dart';
import '../models/text_overlay.dart';

class TextOverlayScreen extends StatefulWidget {
  final String imagePath;
  final String extractedText;
  final List<TextBlock> textBlocks;

  const TextOverlayScreen({
    super.key,
    required this.imagePath,
    required this.extractedText,
    required this.textBlocks,
  });

  @override
  State<TextOverlayScreen> createState() => _TextOverlayScreenState();
}

class _TextOverlayScreenState extends State<TextOverlayScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final TextEditingController _textController = TextEditingController();

  List<TextOverlay> _overlays = [];
  String _selectedFont = 'Roboto';
  double _fontSize = 20;
  Color _textColor = Colors.black;
  FontWeight _fontWeight = FontWeight.normal;
  bool _isItalic = false;

  final List<String> _availableFonts = [
    'Roboto',
    'Open Sans',
    'Lato',
    'Montserrat',
    'Poppins',
    'Raleway',
    'Dancing Script',
    'Pacifico',
    'Bebas Neue',
  ];

  @override
  void initState() {
    super.initState();
    _textController.text = widget.extractedText;
  }

  void _addTextOverlay() {
    if (_textController.text.isNotEmpty) {
      setState(() {
        _overlays.add(
          TextOverlay(
            text: _textController.text,
            position: Offset(50, 50 + (_overlays.length * 30).toDouble()),
            fontFamily: _selectedFont,
            fontSize: _fontSize,
            color: _textColor,
            fontWeight: _fontWeight,
            isItalic: _isItalic,
          ),
        );
      });
    }
  }

  void _updateOverlay(int index, TextOverlay overlay) {
    setState(() {
      _overlays[index] = overlay;
    });
  }

  void _deleteOverlay(int index) {
    setState(() {
      _overlays.removeAt(index);
    });
  }

  // Future<void> _saveImage() async {
  //   try {
  //     final Uint8List? image = await _screenshotController.capture();
  //     if (image != null) {
  //       final result = await ImageGallerySaver.saveImage(
  //         image,
  //         quality: 100,
  //         name: 'ocr_edited_${DateTime.now().millisecondsSinceEpoch}',
  //       );

  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text(
  //             result['isSuccess']
  //                 ? 'Image saved to gallery!'
  //                 : 'Failed to save',
  //           ),
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Error: ${e.toString()}')),
  //     );
  //   }
  // }

  Future<void> _saveImage() async {
    try {
      final Uint8List? imageBytes = await _screenshotController.capture();

      if (imageBytes != null) {
        // Save to a temporary file first
        final tempDir = await getTemporaryDirectory();
        final file = await File(
                '${tempDir.path}/ocr_${DateTime.now().millisecondsSinceEpoch}.png')
            .writeAsBytes(imageBytes);

        // Save image to gallery
        final result = await ImageGallerySaverPlus.saveImage(
          imageBytes,
          name: 'ocr_${DateTime.now().millisecondsSinceEpoch}',
          quality: 100,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.isSuccess ? 'Image saved to gallery!' : 'Failed to save',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit & Overlay Text'),
        actions: [
          IconButton(
            onPressed: _saveImage,
            icon: const Icon(Icons.save),
            tooltip: 'Save Image',
          ),
        ],
      ),
      body: Column(
        children: [
          // Image with overlays
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.grey[200],
              child: Screenshot(
                controller: _screenshotController,
                child: Stack(
                  children: [
                    Center(
                      child: Image.file(
                        File(widget.imagePath),
                        fit: BoxFit.contain,
                      ),
                    ),
                    ..._overlays.asMap().entries.map((entry) {
                      return DraggableTextWidget(
                        overlay: entry.value,
                        onUpdate: (overlay) =>
                            _updateOverlay(entry.key, overlay),
                        onDelete: () => _deleteOverlay(entry.key),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),

          // Text Editor Panel
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Text Input
                  TextField(
                    controller: _textController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Text Content',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Font Selection and Size
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedFont,
                          decoration: const InputDecoration(
                            labelText: 'Font',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                          ),
                          items: _availableFonts.map((font) {
                            return DropdownMenuItem(
                              value: font,
                              child: Text(font, style: TextStyle(fontSize: 14)),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedFont = value!);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 100,
                        child: Row(
                          children: [
                            const Text('Size: '),
                            Expanded(
                              child: Slider(
                                value: _fontSize,
                                min: 10,
                                max: 50,
                                onChanged: (value) {
                                  setState(() => _fontSize = value);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Style Options
                  Row(
                    children: [
                      // Color Picker
                      IconButton(
                        onPressed: () => _showColorPicker(),
                        icon: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: _textColor,
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),

                      // Bold
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _fontWeight = _fontWeight == FontWeight.bold
                                ? FontWeight.normal
                                : FontWeight.bold;
                          });
                        },
                        icon: const Icon(Icons.format_bold),
                        color: _fontWeight == FontWeight.bold
                            ? Theme.of(context).primaryColor
                            : null,
                      ),

                      // Italic
                      IconButton(
                        onPressed: () {
                          setState(() => _isItalic = !_isItalic);
                        },
                        icon: const Icon(Icons.format_italic),
                        color:
                            _isItalic ? Theme.of(context).primaryColor : null,
                      ),

                      const Spacer(),

                      // Add Button
                      ElevatedButton.icon(
                        onPressed: _addTextOverlay,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Text'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Color'),
          content: Wrap(
            spacing: 10,
            children: [
              Colors.black,
              Colors.white,
              Colors.red,
              Colors.blue,
              Colors.green,
              Colors.yellow,
              Colors.orange,
              Colors.purple,
              Colors.pink,
              Colors.teal,
            ].map((color) {
              return GestureDetector(
                onTap: () {
                  setState(() => _textColor = color);
                  Navigator.pop(context);
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
