import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../providers/text_overlay_provider.dart';

class ImageEditorScreen extends StatefulWidget {
  final String imagePath;

  const ImageEditorScreen({super.key, required this.imagePath});

  @override
  State<ImageEditorScreen> createState() => _ImageEditorScreenState();
}

class _ImageEditorScreenState extends State<ImageEditorScreen> {
  final TextRecognizer _textRecognizer = TextRecognizer();
  bool _isProcessing = false;
  String _extractedText = '';
  List<TextBlock> _textBlocks = [];
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _extractTextFromImage();
  }

  Future<void> _extractTextFromImage() async {
    setState(() => _isProcessing = true);

    try {
      final inputImage = InputImage.fromFilePath(widget.imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      setState(() {
        _extractedText = recognizedText.text;
        _textBlocks = recognizedText.blocks;
        _textController.text = _extractedText;
        _isProcessing = false;
      });

      Provider.of<TextOverlayProvider>(context, listen: false)
          .setExtractedText(_extractedText);
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error extracting text: $e')),
      );
    }
  }

  @override
  void dispose() {
    _textRecognizer.close();
    _textController.dispose();
    super.dispose();
  }

  void _openImagePreview() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text("Preview Image")),
          body: InteractiveViewer(
            child: Center(
              child: Image.file(File(widget.imagePath)),
            ),
          ),
        ),
      ),
    );
  }

  // Future<void> _previewPdf() async {
  //   final doc = pw.Document();

  //   doc.addPage(
  //     pw.Page(
  //       build: (pw.Context context) {
  //         return pw.Column(
  //           crossAxisAlignment: pw.CrossAxisAlignment.start,
  //           children: [
  //             pw.Text("Extracted Text",
  //                 style: pw.TextStyle(
  //                   fontSize: 20,
  //                   fontWeight: pw.FontWeight.bold,
  //                 )),
  //             pw.SizedBox(height: 10),
  //             pw.Text(_textController.text,
  //                 style: const pw.TextStyle(fontSize: 14)),
  //           ],
  //         );
  //       },
  //     ),
  //   );

  //   await Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (_) => PdfPreview(
  //         build: (format) => doc.save(),
  //         allowPrinting: true,
  //         allowSharing: true,
  //         pdfFileName: "extracted_text.pdf",
  //       ),
  //     ),
  //   );
  // }

  Future<void> _previewPdf() async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        build: (pw.Context context) => [
          pw.Text(
            "Extracted Text",
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Paragraph(
            text: _textController.text,
            style: const pw.TextStyle(fontSize: 14),
          ),
        ],
      ),
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfPreview(
          build: (format) => doc.save(),
          allowPrinting: true,
          allowSharing: true,
          pdfFileName: "extracted_text.pdf",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Extract Text'),
        actions: [
          if (!_isProcessing && _extractedText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: _openImagePreview,
                child: SizedBox(
                  height: 30,
                  width: 25,
                  child: Image.file(
                    File(widget.imagePath),
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
          if (_extractedText.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: _previewPdf,
              tooltip: "Preview PDF",
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isProcessing
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 20),
                        Text('Extracting text...'),
                      ],
                    ),
                  )
                : _extractedText.isEmpty
                    ? const Center(
                        child: Text(
                          'No text found in the image',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _textController,
                                maxLines: null,
                                expands: true,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: "Edit Extracted Text",
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.copy),
                                  label: const Text("Copy"),
                                  onPressed: () {
                                    // Clipboard.setData(
                                    //   ClipboardData(text: _textController.text),
                                    // );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text("Text copied!")),
                                    );
                                  },
                                ),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.picture_as_pdf),
                                  label: const Text("Preview PDF"),
                                  onPressed: _previewPdf,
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
}








// import 'package:flutter/material.dart';
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// import 'package:provider/provider.dart';
// import 'dart:io';
// import '../providers/text_overlay_provider.dart';
// import 'text_overlay_screen.dart';

// class ImageEditorScreen extends StatefulWidget {
//   final String imagePath;

//   const ImageEditorScreen({super.key, required this.imagePath});

//   @override
//   State<ImageEditorScreen> createState() => _ImageEditorScreenState();
// }

// class _ImageEditorScreenState extends State<ImageEditorScreen> {
//   final TextRecognizer _textRecognizer = TextRecognizer();
//   bool _isProcessing = false;
//   String _extractedText = '';
//   List<TextBlock> _textBlocks = [];

//   @override
//   void initState() {
//     super.initState();
//     _extractTextFromImage();
//   }

//   Future<void> _extractTextFromImage() async {
//     setState(() => _isProcessing = true);

//     try {
//       final inputImage = InputImage.fromFilePath(widget.imagePath);
//       final RecognizedText recognizedText =
//           await _textRecognizer.processImage(inputImage);

//       setState(() {
//         _extractedText = recognizedText.text;
//         _textBlocks = recognizedText.blocks;
//         _isProcessing = false;
//       });

//       // Store in provider for later use
//       Provider.of<TextOverlayProvider>(context, listen: false)
//           .setExtractedText(_extractedText);
//     } catch (e) {
//       setState(() => _isProcessing = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error extracting text: ${e.toString()}')),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _textRecognizer.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Extract Text'),
//         actions: [
//           if (_extractedText.isNotEmpty)
//             TextButton(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => TextOverlayScreen(
//                       imagePath: widget.imagePath,
//                       extractedText: _extractedText,
//                       textBlocks: _textBlocks,
//                     ),
//                   ),
//                 );
//               },
//               child: const Text(
//                 'Edit Text',
//                 style: TextStyle(color: Colors.white),
//               ),
//             ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Processing Indicator or Text Content
//           Expanded(
//             child: _isProcessing
//                 ? const Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         CircularProgressIndicator(),
//                         SizedBox(height: 20),
//                         Text('Extracting text...'),
//                       ],
//                     ),
//                   )
//                 : _extractedText.isEmpty
//                     ? const Center(
//                         child: Text(
//                           'No text found in the image',
//                           style: TextStyle(fontSize: 16),
//                         ),
//                       )
//                     : ListView(
//                         padding: const EdgeInsets.all(16),
//                         children: [
//                           Row(
//                             children: [
//                               const Text(
//                                 'Extracted Text:',
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               // Image Preview
//                               Container(
//                                 height: 50,
//                                 width: double.infinity,
//                                 color: Colors.black12,
//                                 child: Image.file(
//                                   File(widget.imagePath),
//                                   fit: BoxFit.contain,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 10),
//                           Container(
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: Colors.grey[100],
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(color: Colors.grey[300]!),
//                             ),
//                             child: SelectableText(
//                               _extractedText,
//                               style: const TextStyle(fontSize: 16),
//                             ),
//                           ),
//                         ],
//                       ),
//           ),
//         ],
//       ),
//     );
//   }
// }
